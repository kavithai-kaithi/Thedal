import { GoogleGenerativeAI } from '@google/generative-ai';

const apiKey = import.meta.env.VITE_GEMINI_API_KEY;
const isValidApiKey = apiKey && apiKey.startsWith('AIzaSy');
const genAI = new GoogleGenerativeAI(isValidApiKey ? apiKey : 'mock-key');

export const getCollegeInsights = async (collegeName: string, location: string) => {
  if (!isValidApiKey) {
    console.warn('Missing or invalid VITE_GEMINI_API_KEY, returning mock details.');
    await new Promise(resolve => setTimeout(resolve, 100));
    return {
      overview: `${collegeName} is a premier educational institution situated in ${location}. It is renowned for its high academic standards, expert faculty, and comprehensive development environment.`,
      placement: "The college has a stellar placement record. Top tier organizations such as Google, Microsoft, Amazon, Infosys, and TCS visit the campus regularly. The average annual package is around 8-15 LPA.",
      infrastructure: "Features a modern campus equipped with high-speed campus-wide Wi-Fi, sophisticated science & computer labs, extensive libraries, and state-of-the-art sports and recreation centers.",
      campusLife: "Offers a highly active and enriching campus experience, hosting annual cultural fests, national-level tech symposia, and various student-run interest clubs.",
      rating: "4.7",
      alumniMessage: "TCE shaped my engineering basics and gave me lifelong values. The freedom to build projects in the lab was the highlight of my campus years."
    };
  }

  try {
    const model = genAI.getGenerativeModel({ model: 'gemini-flash-latest' });
    const prompt = `Provide detailed insights for the college: ${collegeName} located in ${location}. 
    Format the response as a JSON object with the following keys exactly: "overview", "placement", "infrastructure", "campusLife", "rating", "alumniMessage". 
    "overview", "placement", "infrastructure", "campusLife" should be unique, distinct, and realistic 2-3 sentence descriptive paragraphs. 
    "rating" should be a decimal rating between 4.0 and 5.0 (as a string, e.g. "4.7").
    "alumniMessage" should be a realistic and inspiring quote from an alumnus of this specific college (under 30 words).
    Ensure valid JSON output without markdown formatting.`;

    const result = await model.generateContent(prompt);
    const response = await result.response;
    const text = response.text();
    
    // Parse the JSON block from text, handling potential markdown ticks
    let cleanText = text.replace(/```json/gi, '').replace(/```/g, '').trim();
    return JSON.parse(cleanText);
  } catch (error) {
    console.warn("Gemini API call failed, falling back to mock details. Error:", error);
    return {
      overview: `${collegeName} is a premier educational institution situated in ${location}. It is renowned for its high academic standards, expert faculty, and comprehensive development environment.`,
      placement: "The college has a stellar placement record. Top tier organizations such as Google, Microsoft, Amazon, Infosys, and TCS visit the campus regularly. The average annual package is around 8-15 LPA.",
      infrastructure: "Features a modern campus equipped with high-speed campus-wide Wi-Fi, sophisticated science & computer labs, extensive libraries, and state-of-the-art sports and recreation centers.",
      campusLife: "Offers a highly active and enriching campus experience, hosting annual cultural fests, national-level tech symposia, and various student-run interest clubs.",
      rating: "4.5",
      alumniMessage: "An incredible campus that gave me the technical skills and leadership traits needed to succeed in the global tech workspace."
    };
  }
};

export interface ChatMessage {
  role: 'user' | 'model';
  content: string;
}

const getMockResponse = async (userMessage: string): Promise<{ reply: string; navigate?: string | null; searchCollege?: string | null }> => {
  await new Promise(resolve => setTimeout(resolve, 100));
  const msg = userMessage.toLowerCase();
  
  if (msg.includes('profile') || msg.includes('my page') || msg.includes('settings')) {
    return {
      reply: "I'm navigating you to your Profile page where you can manage your personal preferences, target cutoff marks, and contact details.",
      navigate: "/profile"
    };
  }
  if (msg.includes('map') || msg.includes('dashboard') || msg.includes('explore') || msg.includes('search') || msg.includes('find')) {
    const found = msg.match(/(mepco|ramco|tce|kalasalingam|college\s+\w+|\w+\s+college|iit|nit)/i);
    return {
      reply: `Heading to the Interactive Map Finder. Let me look up "${found ? found[0] : 'your selected college'}" for you.`,
      navigate: "/dashboard",
      searchCollege: found ? found[0] : "Mepco Schlenk"
    };
  }
  if (msg.includes('admin') || msg.includes('manage') || msg.includes('control')) {
    return {
      reply: "Taking you to the Admin Portal. Log in there to manage institutions, update coordinates, or edit details.",
      navigate: "/admin-login"
    };
  }
  if (msg.includes('login') || msg.includes('sign in') || msg.includes('register') || msg.includes('sign up')) {
    return {
      reply: "Opening the Student Login Portal. You can register a new account or log in to save your college shortlists.",
      navigate: "/login"
    };
  }
  if (msg.includes('home') || msg.includes('welcome') || msg.includes('landing')) {
    return {
      reply: "Let's head back to the Home page of Thedal.",
      navigate: "/"
    };
  }
  if (msg.includes('cutoff') || msg.includes('marks') || msg.includes('admission') || msg.includes('seat')) {
    return {
      reply: "Admission cutoffs depend on college tier and department choices. Go to the 'Dashboard' page, search for a college, and click on details to see specific placement stats and details, or set up your Profile to match your score!"
    };
  }
  if (msg.includes('placement') || msg.includes('job') || msg.includes('package') || msg.includes('salary')) {
    return {
      reply: "Many top-tier colleges offer stellar placement packages averaging 8-15 LPA with recruiters like Google, TCS, and Amazon. Open the 'Dashboard' map, choose any college marker, and check its Placement Insights tab!"
    };
  }

  return {
    reply: `Interesting question! Since I'm running in demo/offline mode, I can easily help you navigate. Try saying "take me to dashboard", "go to my profile", "navigate to login", or ask where to find placements!`
  };
};

export const getChatbotResponse = async (
  userMessage: string,
  history: ChatMessage[],
  currentPath: string
): Promise<{ reply: string; navigate?: string | null; searchCollege?: string | null }> => {
  const formattedHistory = history
    .map(msg => `${msg.role === 'user' ? 'Student' : 'Assistant'}: ${msg.content}`)
    .join('\n');

  if (!isValidApiKey) {
    return getMockResponse(userMessage);
  }

  try {
    const model = genAI.getGenerativeModel({ model: 'gemini-flash-latest' });
    const prompt = `You are "Thiravi", a helpful and knowledgeable Student Counselor & Navigation AI Assistant for "Thedal".
The user is currently on the path: "${currentPath}".

Your job is to:
1. Answer the student's doubts about colleges, engineering/medical courses, admission advice, maps, or college search.
2. Guide/navigate the user if they want to go to a specific page on this website. The available pages (routes) are:
   - "/" : The Home/Landing page (with hero section and features overview).
   - "/login" : Student Login/Registration.
   - "/dashboard" : The Thedal Map Dashboard. This is where they can search colleges, view them on the map, and get AI insights.
   - "/profile" : The Student Profile management page.
   - "/admin" : The Admin Control Panel (requires admin login).
   - "/admin-login" : The Admin Login page.
3. If they ask to find or search for a specific college (e.g. "search for TCE", "find Mepco", "show me IIT Madras on the map"), extract the college name and output it in the "searchCollege" field, and set the "navigate" field to "/dashboard" if they are not already there.

CRITICAL: Return your response EXACTLY as a JSON object, with no formatting or backticks around the JSON.
Schema:
{
  "reply": "Your conversational answer, which can include simple markdown details, bullet points, advice, etc. Keep it friendly and concise (1-3 sentences).",
  "navigate": "/target-route" or null,
  "searchCollege": "Exact name of college to search" or null
}

Chat History:
${formattedHistory}

Student's message:
"${userMessage}"`;

    const result = await model.generateContent(prompt);
    const response = await result.response;
    const text = response.text();
    
    // Robust extraction of JSON substring
    const startIdx = text.indexOf('{');
    const endIdx = text.lastIndexOf('}');
    if (startIdx !== -1 && endIdx !== -1) {
      const jsonStr = text.substring(startIdx, endIdx + 1);
      return JSON.parse(jsonStr);
    }
    
    let cleanText = text.replace(/```json/gi, '').replace(/```/g, '').trim();
    return JSON.parse(cleanText);
  } catch (error) {
    console.warn("Gemini chatbot API error, using smart local counselor fallback:", error);
    return getMockResponse(userMessage);
  }
};

