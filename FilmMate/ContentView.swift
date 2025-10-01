//
//  ContentView.swift
//  FilmMate
//
//  Created by Onur İldeniz on 1.10.2025.
//


import SwiftUI

// API Film modeli
struct Film: Identifiable, Decodable {
    let id: Int
    let title: String
    let overview: String
    let poster_path: String
    let vote_average: Double
}

// API cevabı modeli
struct FilmResponse: Decodable {
    let results: [Film]
}

// 🌟 Kategoriler ve TMDB genre ID'leri
let categories = [
    ("Aksiyon", 28),
    ("Komedi", 35),
    ("Bilim Kurgu", 878)
]

// 🌟 Ana ekran
struct HomeView: View {
    @State private var categoryFilms: [CategoryFilms] = []
    @State private var animateButton = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Hoşgeldiniz yazısı
                    Text("🎬 Film Mate uygulamasına hoşgeldiniz")
                        .font(.largeTitle)
                        .bold()
                        .multilineTextAlignment(.center)
                        .padding()
                    
                    // 🌟 Önerilere Git butonu animasyonlu
                    NavigationLink(destination: RecommendationsView()) {
                        Text("Önerilere Git")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding()
                            .frame(width: 220)
                            .background(Color.blue)
                            .cornerRadius(12)
                            .shadow(radius: 5)
                            .scaleEffect(animateButton ? 1.05 : 1.0)
                            .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: animateButton)
                    }
                    .padding(.horizontal)
                    .onAppear { animateButton = true }
                    
                    // Kategori kartları
                    ForEach(categoryFilms, id: \.category) { cat in
                        VStack(alignment: .leading) {
                            Text(cat.category)
                                .font(.title2)
                                .bold()
                                .padding(.horizontal)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 15) {
                                    ForEach(cat.films) { film in
                                        NavigationLink(destination: FilmDetailView(film: film)) {
                                            VStack {
                                                AsyncImage(url: URL(string: "https://image.tmdb.org/t/p/w500\(film.poster_path)")) { image in
                                                    image.resizable().scaledToFill()
                                                } placeholder: {
                                                    Color.gray
                                                }
                                                .frame(width: 120, height: 180)
                                                .cornerRadius(12)
                                                .shadow(radius: 6)
                                                
                                                Text(film.title)
                                                    .font(.caption)
                                                    .frame(width: 120)
                                                    .lineLimit(2)
                                                    .multilineTextAlignment(.center)
                                            }
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                    }
                    
                    Spacer()
                }
            }
            .task { await loadCategoryFilms() }
        }
    }
    
    // Her kategoriye göre film çek
    func loadCategoryFilms() async {
        let apiKey = "81fcc0369e32edb18c5178974dcd4c3a"
        var tempCategories: [CategoryFilms] = []
        
        for (name, genreID) in categories {
            let urlString = "https://api.themoviedb.org/3/discover/movie?api_key=\(apiKey)&with_genres=\(genreID)&language=tr-TR&page=1"
            guard let url = URL(string: urlString) else { continue }
            
            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                let decoded = try JSONDecoder().decode(FilmResponse.self, from: data)
                tempCategories.append(CategoryFilms(category: name, films: decoded.results))
            } catch {
                print("Hata: \(error)")
            }
        }
        
        DispatchQueue.main.async { self.categoryFilms = tempCategories }
    }
}

// Filmleri kategoriye ayırmak için model
struct CategoryFilms {
    let category: String
    let films: [Film]
}

// 🌟 Film detay ekranı
struct FilmDetailView: View {
    let film: Film
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 15) {
                AsyncImage(url: URL(string: "https://image.tmdb.org/t/p/w500\(film.poster_path)")) { image in
                    image.resizable().scaledToFit()
                } placeholder: {
                    Color.gray
                }
                .cornerRadius(12)
                
                Text(film.title)
                    .font(.title)
                    .bold()
                
                Text("IMDB Puanı: \(String(format: "%.1f", film.vote_average))/10")
                    .font(.subheadline)
                    .foregroundColor(.orange)
                
                Text(film.overview)
                    .font(.body)
                    .padding(.top, 5)
            }
            .padding()
        }
        .navigationTitle(film.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// 🌟 Öneriler ekranı (API’den veri çekiyor ve tıklayınca FilmDetailView açılıyor)
struct RecommendationsView: View {
    @State private var films: [Film] = []
    
    var body: some View {
        List(films) { film in
            NavigationLink(destination: FilmDetailView(film: film)) {
                HStack(alignment: .top, spacing: 15) {
                    AsyncImage(url: URL(string: "https://image.tmdb.org/t/p/w500\(film.poster_path)")) { image in
                        image.resizable()
                    } placeholder: {
                        Color.gray
                    }
                    .frame(width: 80, height: 120)
                    .cornerRadius(8)
                    
                    VStack(alignment: .leading, spacing: 5) {
                        Text(film.title)
                            .font(.headline)
                        Text(film.overview)
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .lineLimit(3)
                    }
                }
                .padding(.vertical, 5)
            }
        }
        .navigationTitle("Önerilen Filmler")
        .task { await fetchFilms() }
    }
    
    func fetchFilms() async {
        let apiKey = "81fcc0369e32edb18c5178974dcd4c3a"
        let urlString = "https://api.themoviedb.org/3/movie/popular?api_key=\(apiKey)&language=tr-TR&page=1"
        guard let url = URL(string: urlString) else { return }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoded = try JSONDecoder().decode(FilmResponse.self, from: data)
            DispatchQueue.main.async { self.films = decoded.results }
        } catch {
            print("Hata: \(error)")
        }
    }
}

// 🌟 Başlangıç view
struct ContentView: View {
    var body: some View {
        HomeView()
    }
}

// Preview
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
