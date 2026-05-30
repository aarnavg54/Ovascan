import SwiftUI
import MapKit

// MARK: - Resources View

struct ResourcesView: View {
    
    // MARK: - State
    @State private var locationQuery = ""
    @State private var searchResults: [MKMapItem] = []
    @State private var isSearching = false
    @State private var errorMessage: String?
    @State private var searchRadius: Double = 10000 // Start with 10km
    
    // MARK: - Models
    
    struct Article: Identifiable {
        let id = UUID()
        let title: String
        let source: String
        let url: URL
        let icon: String
        
        var iconColor: Color {
            switch source {
            case let s where s.contains("PubMed"):
                return .indigo
            case let s where s.contains("Mayo"):
                return .teal
            case let s where s.contains("Cleveland"):
                return .green
            case let s where s.contains("Nature"):
                return .purple
            case let s where s.contains("Springer"):
                return .orange
            case let s where s.contains("Cancer Research"):
                return .blue
            default:
                return .gray
            }
        }
    }
    
    // MARK: - Data
    
    let articles: [Article] = [
        Article(
            title: "Ovarian Cancer in the World: Epidemiology and Risk Factors",
            source: "NIH • PubMed Central",
            url: URL(string: "https://pmc.ncbi.nlm.nih.gov/articles/PMC6500433/")!,
            icon: "globe.americas.fill"
        ),
        Article(
            title: "Ovarian Cysts: Diagnosis and Treatment",
            source: "Mayo Clinic",
            url: URL(string: "https://www.mayoclinic.org/diseases-conditions/ovarian-cysts/diagnosis-treatment/drc-20353411")!,
            icon: "cross.case.fill"
        ),
        Article(
            title: "Ovarian Cancer: Symptoms, Causes, Treatment, and More",
            source: "Medical News Today",
            url: URL(string: "https://www.medicalnewstoday.com/articles/159675")!,
            icon: "doc.text.magnifyingglass"
        ),
        Article(
            title: "Ovarian Cancer Imaging",
            source: "NIH • PubMed Central",
            url: URL(string: "https://pmc.ncbi.nlm.nih.gov/articles/PMC6134923/")!,
            icon: "waveform.path.ecg"
        ),
        Article(
            title: "Pelvic Ultrasound: Purpose and Procedure",
            source: "Cleveland Clinic",
            url: URL(string: "https://my.clevelandclinic.org/health/diagnostics/4997-pelvic-ultrasound")!,
            icon: "waveform"
        ),
        Article(
            title: "Imaging Techniques for Ovarian Cancer",
            source: "NIH • PubMed Central",
            url: URL(string: "https://pmc.ncbi.nlm.nih.gov/articles/PMC6134923/")!,
            icon: "camera.viewfinder"
        ),
        Article(
            title: "Types of Ovarian Cancer",
            source: "Cancer Research UK",
            url: URL(string: "https://www.cancerresearchuk.org/about-cancer/ovarian-cancer/types")!,
            icon: "list.bullet.rectangle"
        ),
        Article(
            title: "Latest Research & News on Ovarian Cancer",
            source: "Nature",
            url: URL(string: "https://www.nature.com/subjects/ovarian-cancer")!,
            icon: "newspaper.fill"
        ),
        Article(
            title: "Journal of Ovarian Research",
            source: "Springer",
            url: URL(string: "https://link.springer.com/journal/13048/articles")!,
            icon: "book.closed.fill"
        ),
        Article(
            title: "MR Imaging of Ovarian Tumors",
            source: "NIH • PubMed Central",
            url: URL(string: "https://pmc.ncbi.nlm.nih.gov/articles/PMC4729709/")!,
            icon: "brain.head.profile"
        )
    ]
    
    // MARK: - View
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                
                // MARK: - Location Search Bar
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("Find Nearby Services")
                        .font(.title2.bold())
                        .padding(.horizontal)
                    
                    HStack(spacing: 12) {
                        
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.secondary)
                        
                        TextField("Enter city or ZIP code", text: $locationQuery)
                            .textInputAutocapitalization(.words)
                            .keyboardType(.default)
                            .disableAutocorrection(true)
                            .font(.subheadline)
                            .submitLabel(.search)
                            .onSubmit {
                                searchLocation()
                            }
                        
                        if isSearching {
                            ProgressView()
                                .scaleEffect(0.8)
                        } else if !locationQuery.isEmpty {
                            Button {
                                locationQuery = ""
                                searchResults = []
                                errorMessage = nil
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.secondary.opacity(0.7))
                            }
                        }
                    }
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(.ultraThinMaterial)
                    )
                    .padding(.horizontal)
                    
                    if let error = errorMessage {
                        Text(error)
                            .font(.caption)
                            .foregroundColor(.red)
                            .padding(.horizontal)
                    }
                }
                
                // MARK: - Clinical Services
                
                Text("Clinical Services")
                    .font(.title2.bold())
                    .padding(.horizontal)
                
                if searchResults.isEmpty && !isSearching {
                    VStack(spacing: 12) {
                        Image(systemName: "map.fill")
                            .font(.system(size: 48))
                            .foregroundColor(.secondary.opacity(0.5))
                        
                        Text("Enter a location to find nearby clinics")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            ForEach(searchResults, id: \.self) { item in
                                ClinicCard(mapItem: item)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                
                // MARK: - Articles
                
                Text("Articles")
                    .font(.title2.bold())
                    .padding(.horizontal)
                
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(articles) { article in
                        ArticleRow(article: article)
                    }
                }
                .padding(.horizontal)
                
                // MARK: - Disclaimer
                
                VStack(alignment: .leading, spacing: 8) {
                    Label("Educational Use Only", systemImage: "exclamationmark.triangle.fill")
                        .font(.headline)
                        .foregroundColor(.orange)
                    
                    Text("This content is provided for educational purposes only and does not constitute medical advice. Please consult a qualified healthcare professional.")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.leading)
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.orange.opacity(0.08))
                )
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .navigationTitle("Resources")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // MARK: - Helper Methods
    
    private func searchLocation() {
        guard !locationQuery.isEmpty else { return }
        
        isSearching = true
        errorMessage = nil
        searchResults = []
        searchRadius = 10000 // Reset to 10km
        
        // Geocode the location first
        let geocoder = CLGeocoder()
        geocoder.geocodeAddressString(locationQuery) { placemarks, error in
            guard let placemark = placemarks?.first,
                  let location = placemark.location else {
                self.isSearching = false
                self.errorMessage = "Could not find location. Please try again."
                return
            }
            
            // Search for nearby medical facilities with progressive radius expansion
            searchNearbyFacilities(around: location.coordinate, attempt: 1)
        }
    }
    
    private func searchNearbyFacilities(around coordinate: CLLocationCoordinate2D, attempt: Int) {
        // More specific and relevant search terms
        let searchTerms = [
            "radiology imaging center",
            "diagnostic imaging",
            "ultrasound clinic",
            "medical imaging center",
            "women's imaging center",
            "hospital radiology",
            "MRI CT scan center"
        ]
        
        var allResults: [MKMapItem] = []
        let group = DispatchGroup()
        
        // Use progressively larger search radius
        let currentRadius = searchRadius * Double(attempt)
        
        for term in searchTerms {
            group.enter()
            
            let request = MKLocalSearch.Request()
            request.naturalLanguageQuery = term
            request.region = MKCoordinateRegion(
                center: coordinate,
                latitudinalMeters: currentRadius,
                longitudinalMeters: currentRadius
            )
            request.resultTypes = [.pointOfInterest]
            
            let search = MKLocalSearch(request: request)
            search.start { response, error in
                defer { group.leave() }
                
                if let items = response?.mapItems {
                    // Filter for more relevant results
                    let filtered = items.filter { item in
                        guard let name = item.name?.lowercased() else { return false }
                        let categories = item.pointOfInterestCategory?.rawValue.lowercased() ?? ""
                        
                        // Include medical/healthcare related places
                        let relevantKeywords = [
                            "imaging", "radiology", "diagnostic", "ultrasound",
                            "mri", "ct", "scan", "medical center", "hospital",
                            "clinic", "health", "women's health", "obstetric",
                            "gynecolog", "cancer center"
                        ]
                        
                        // Exclude irrelevant results
                        let excludeKeywords = [
                            "restaurant", "hotel", "store", "shop", "cafe",
                            "bank", "gas", "pharmacy", "urgent care",
                            "dental", "veterinary", "pet"
                        ]
                        
                        let hasRelevant = relevantKeywords.contains { name.contains($0) || categories.contains($0) }
                        let hasExcluded = excludeKeywords.contains { name.contains($0) }
                        
                        return hasRelevant && !hasExcluded
                    }
                    
                    allResults.append(contentsOf: filtered)
                }
            }
        }
        
        group.notify(queue: .main) {
            // Remove duplicates based on name and location
            let uniqueResults = self.removeDuplicates(from: allResults)
            
            // Sort by distance from search coordinate
            let sortedResults = uniqueResults.sorted { item1, item2 in
                let distance1 = item1.placemark.location?.distance(from: CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)) ?? Double.infinity
                let distance2 = item2.placemark.location?.distance(from: CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)) ?? Double.infinity
                return distance1 < distance2
            }
            
            // If we found results, display them
            if !sortedResults.isEmpty {
                self.searchResults = Array(sortedResults.prefix(10))
                self.isSearching = false
                self.errorMessage = nil
            } else {
                // Expand search radius and try again (up to 3 attempts)
                if attempt < 3 {
                    self.searchNearbyFacilities(around: coordinate, attempt: attempt + 1)
                } else {
                    // Final fallback: search for general hospitals/medical centers
                    self.fallbackSearch(around: coordinate)
                }
            }
        }
    }
    
    private func fallbackSearch(around coordinate: CLLocationCoordinate2D) {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = "hospital medical center"
        request.region = MKCoordinateRegion(
            center: coordinate,
            latitudinalMeters: 100000, // 100km radius for fallback
            longitudinalMeters: 100000
        )
        request.resultTypes = [.pointOfInterest]
        
        let search = MKLocalSearch(request: request)
        search.start { response, error in
            DispatchQueue.main.async {
                if let items = response?.mapItems, !items.isEmpty {
                    // Sort by distance
                    let sortedResults = items.sorted { item1, item2 in
                        let distance1 = item1.placemark.location?.distance(from: CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)) ?? Double.infinity
                        let distance2 = item2.placemark.location?.distance(from: CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)) ?? Double.infinity
                        return distance1 < distance2
                    }
                    
                    self.searchResults = Array(sortedResults.prefix(10))
                    self.errorMessage = "Showing nearest medical facilities (may be far from your location)"
                } else {
                    self.errorMessage = "Unable to find medical facilities. Please try a different location."
                }
                self.isSearching = false
            }
        }
    }
    
    private func removeDuplicates(from items: [MKMapItem]) -> [MKMapItem] {
        var seen = Set<String>()
        var unique: [MKMapItem] = []
        
        for item in items {
            // Create a unique identifier based on name and approximate location
            let name = item.name ?? "unknown"
            let lat = String(format: "%.3f", item.placemark.coordinate.latitude)
            let lon = String(format: "%.3f", item.placemark.coordinate.longitude)
            let identifier = "\(name)-\(lat)-\(lon)"
            
            if !seen.contains(identifier) {
                seen.insert(identifier)
                unique.append(item)
            }
        }
        
        return unique
    }
}

// MARK: - Clinic Card

struct ClinicCard: View {
    let mapItem: MKMapItem
    
    var body: some View {
        Button {
            openInGoogleMaps()
        } label: {
            ZStack(alignment: .bottomLeading) {
                
                // Background with snapshot
                MapSnapshotView(mapItem: mapItem)
                    .frame(width: 280, height: 170)
                    .clipped()
                
                // Gradient overlay
                LinearGradient(
                    colors: [.black.opacity(0.7), .clear],
                    startPoint: .bottom,
                    endPoint: .top
                )
                
                // Text content
                VStack(alignment: .leading, spacing: 4) {
                    Text(mapItem.name ?? "Unknown Location")
                        .font(.headline)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                    
                    if let address = formatAddress(mapItem.placemark) {
                        Text(address)
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.9))
                            .lineLimit(1)
                    }
                    
                    if let phone = mapItem.phoneNumber {
                        Text(phone)
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                .padding()
            }
            .cornerRadius(18)
            .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func formatAddress(_ placemark: MKPlacemark) -> String? {
        var components: [String] = []
        
        if let street = placemark.thoroughfare {
            components.append(street)
        }
        if let city = placemark.locality {
            components.append(city)
        }
        if let state = placemark.administrativeArea {
            components.append(state)
        }
        
        return components.isEmpty ? nil : components.joined(separator: ", ")
    }
    
    private func openInGoogleMaps() {
        guard let coordinate = mapItem.placemark.location?.coordinate else { return }
        
        let name = mapItem.name?.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let lat = coordinate.latitude
        let lon = coordinate.longitude
        
        // Try to open in Google Maps app first
        if let url = URL(string: "comgooglemaps://?q=\(name)&center=\(lat),\(lon)"),
           UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        } else {
            // Fallback to Google Maps web
            if let url = URL(string: "https://www.google.com/maps/search/?api=1&query=\(lat),\(lon)") {
                UIApplication.shared.open(url)
            }
        }
    }
}

// MARK: - Map Snapshot View

struct MapSnapshotView: View {
    let mapItem: MKMapItem
    @State private var snapshotImage: UIImage?
    
    var body: some View {
        Group {
            if let image = snapshotImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    Color.gray.opacity(0.3)
                    
                    VStack(spacing: 8) {
                        Image(systemName: "map.fill")
                            .font(.system(size: 32))
                            .foregroundColor(.white.opacity(0.7))
                        
                        ProgressView()
                            .tint(.white)
                    }
                }
            }
        }
        .onAppear {
            generateSnapshot()
        }
    }
    
    private func generateSnapshot() {
        guard let coordinate = mapItem.placemark.location?.coordinate else { return }
        
        let options = MKMapSnapshotter.Options()
        options.region = MKCoordinateRegion(
            center: coordinate,
            latitudinalMeters: 500,
            longitudinalMeters: 500
        )
        options.size = CGSize(width: 280, height: 170)
        options.mapType = .standard
        
        let snapshotter = MKMapSnapshotter(options: options)
        snapshotter.start { snapshot, error in
            guard let snapshot = snapshot else { return }
            
            let image = UIGraphicsImageRenderer(size: options.size).image { context in
                snapshot.image.draw(at: .zero)
                
                // Draw pin annotation
                let pinView = MKPinAnnotationView(annotation: nil, reuseIdentifier: nil)
                let pinImage = pinView.image
                
                var point = snapshot.point(for: coordinate)
                point.x -= (pinImage?.size.width ?? 0) / 2
                point.y -= (pinImage?.size.height ?? 0)
                
                pinImage?.draw(at: point)
            }
            
            DispatchQueue.main.async {
                self.snapshotImage = image
            }
        }
    }
}

// MARK: - Article Row

struct ArticleRow: View {
    let article: ResourcesView.Article
    
    var body: some View {
        Link(destination: article.url) {
            HStack(alignment: .top, spacing: 14) {
                
                Image(systemName: article.icon)
                    .font(.title3)
                    .foregroundColor(article.iconColor)
                    .frame(width: 28, alignment: .leading)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(article.title)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.leading)
                    
                    Text(article.source)
                        .font(.footnote)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.leading)
                }
                
                Spacer()
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(.ultraThinMaterial)
            )
        }
    }
}
