import { useCallback, useState, useEffect } from 'react';
import { GoogleMap, useJsApiLoader, Marker } from '@react-google-maps/api';
import { useCollegeStore } from '../lib/store';
import type { College } from '../lib/store';

const containerStyle = {
  width: '100%',
  height: '100%'
};

// Centered between Tamil Nadu and Kerala
const defaultCenter = {
  lat: 10.8,
  lng: 77.5
};

// Colleges data loaded dynamically via store

const mapStyles = [
  { elementType: "geometry", stylers: [{ color: "#242f3e" }] },
  { elementType: "labels.text.stroke", stylers: [{ color: "#242f3e" }] },
  { elementType: "labels.text.fill", stylers: [{ color: "#746855" }] },
  {
    featureType: "administrative.locality",
    elementType: "labels.text.fill",
    stylers: [{ color: "#d59563" }],
  },
  {
    featureType: "poi",
    elementType: "labels.text.fill",
    stylers: [{ color: "#d59563" }],
  },
  {
    featureType: "poi.park",
    elementType: "geometry",
    stylers: [{ color: "#263c3f" }],
  },
  {
    featureType: "poi.park",
    elementType: "labels.text.fill",
    stylers: [{ color: "#6b9a76" }],
  },
  {
    featureType: "road",
    elementType: "geometry",
    stylers: [{ color: "#38414e" }],
  },
  {
    featureType: "road",
    elementType: "geometry.stroke",
    stylers: [{ color: "#212a37" }],
  },
  {
    featureType: "road",
    elementType: "labels.text.fill",
    stylers: [{ color: "#9ca5b3" }],
  },
  {
    featureType: "road.highway",
    elementType: "geometry",
    stylers: [{ color: "#746855" }],
  },
  {
    featureType: "road.highway",
    elementType: "geometry.stroke",
    stylers: [{ color: "#1f2835" }],
  },
  {
    featureType: "road.highway",
    elementType: "labels.text.fill",
    stylers: [{ color: "#f3d19c" }],
  },
  {
    featureType: "water",
    elementType: "geometry",
    stylers: [{ color: "#17263c" }],
  },
  {
    featureType: "water",
    elementType: "labels.text.fill",
    stylers: [{ color: "#515c6d" }],
  },
  {
    featureType: "water",
    elementType: "labels.text.stroke",
    stylers: [{ color: "#17263c" }],
  },
];

interface MapProps {
  onCollegeSelect: (college: College) => void;
  selectedCollegeId?: string;
  typeFilter?: 'Engineering' | 'Arts & Science';
}

// Helper to jitter overlapping markers dynamically using a tight, deterministic scatter
const jitterCoordinates = (collegeList: College[]) => {
  const coordCounts: { [key: string]: number } = {};
  return collegeList.map((col) => {
    // Round to 4 decimals (approx 11m precision) to detect overlapping city centers
    const latStr = col.lat.toFixed(4);
    const lngStr = col.lng.toFixed(4);
    const key = `${latStr}_${lngStr}`;

    if (coordCounts[key] !== undefined) {
      coordCounts[key] += 1;
      const count = coordCounts[key];
      
      // Use Golden Angle (137.5 degrees) for natural, organic scattering (sunflower pattern)
      // instead of an artificial perfect circle
      const angle = count * 137.5 * (Math.PI / 180);
      
      // Keep the distance very tightly bounded (max ~400 meters) 
      // so colleges don't end up in the ocean or rivers!
      const maxRadius = 0.004; // ~400 meters
      const distance = Math.min(0.0002 * Math.sqrt(count), maxRadius);
      
      return {
        ...col,
        lat: col.lat + (Math.sin(angle) * distance),
        lng: col.lng + (Math.cos(angle) * distance)
      };
    } else {
      coordCounts[key] = 0;
      return col;
    }
  });
};

export default function Map({ onCollegeSelect, selectedCollegeId, typeFilter }: MapProps) {
  const { colleges } = useCollegeStore();
  const { isLoaded } = useJsApiLoader({
    id: 'google-map-script',
    googleMapsApiKey: import.meta.env.VITE_GOOGLE_MAPS_API_KEY || ''
  });

  const [map, setMap] = useState<google.maps.Map | null>(null);

  // Filter colleges based on type if typeFilter is provided
  const filteredColleges = typeFilter 
    ? colleges.filter(c => c.type === typeFilter) 
    : colleges;

  // Apply jittering to coordinates
  const processedColleges = jitterCoordinates(filteredColleges);
  const selectedCollege = processedColleges.find(c => c.id === selectedCollegeId);

  useEffect(() => {
    if (map && selectedCollege) {
      map.panTo({ lat: selectedCollege.lat, lng: selectedCollege.lng });
      map.setZoom(14);
    }
  }, [map, selectedCollegeId, colleges]);

  const onLoad = useCallback(function callback(map: google.maps.Map) {
    map.setZoom(7);
    setMap(map);
  }, []);

  const onUnmount = useCallback(function callback() {
    setMap(null);
  }, []);

  if (!isLoaded) return <div className="w-full h-full flex items-center justify-center bg-card">Loading Map...</div>;

  return (
    <GoogleMap
      mapContainerStyle={containerStyle}
      center={defaultCenter}
      zoom={7}
      onLoad={onLoad}
      onUnmount={onUnmount}
      options={{
        styles: mapStyles,
        disableDefaultUI: true,
        zoomControl: true,
        minZoom: 3, // Prevent excessive zoom out showing multiple worlds
        maxZoom: 18,
        restriction: {
          latLngBounds: {
            north: 85,
            south: -85,
            west: -180,
            east: 180
          },
          strictBounds: true // Prevent wrapping around the world map
        }
      }}
    >
      {processedColleges.map((college) => (
        <Marker
          key={college.id}
          position={{ lat: college.lat, lng: college.lng }}
          onClick={() => onCollegeSelect(college)}
          animation={
            selectedCollegeId === college.id && map 
            ? google.maps.Animation.BOUNCE 
            : undefined
          }
          icon={{
            url: selectedCollegeId === college.id 
              ? 'http://maps.google.com/mapfiles/ms/icons/blue-dot.png'
              : 'http://maps.google.com/mapfiles/ms/icons/red-dot.png'
          }}
        />
      ))}
    </GoogleMap>
  );
}
