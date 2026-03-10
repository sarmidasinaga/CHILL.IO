// AppCode.swift
// BeingWell
//
// Paste this entire file into your AppCode.swift in Xcode

import SwiftUI
import Speech
import AVFoundation
import Combine


// MARK: - ==================== THEME & DESIGN SYSTEM ====================

extension Color {
    static let mSage       = Color(red: 0.56, green: 0.68, blue: 0.58)
    static let mSageDark   = Color(red: 0.38, green: 0.50, blue: 0.40)
    static let mSageLight  = Color(red: 0.85, green: 0.91, blue: 0.86)
    static let mCream      = Color(red: 0.97, green: 0.95, blue: 0.91)
    static let mWarmWhite  = Color(red: 0.99, green: 0.98, blue: 0.96)
    
    static let mTerracotta = Color(red: 0.80, green: 0.52, blue: 0.40)
    static let mLavender   = Color(red: 0.70, green: 0.65, blue: 0.82)
    static let mDustRose   = Color(red: 0.82, green: 0.62, blue: 0.64)
    static let mSky        = Color(red: 0.60, green: 0.75, blue: 0.82)
    static let mSunrise    = Color(red: 0.93, green: 0.78, blue: 0.55)
    
    static let mCharcoal   = Color(red: 0.22, green: 0.24, blue: 0.23)
    static let mGray       = Color(red: 0.55, green: 0.56, blue: 0.55)
    static let mLightGray  = Color(red: 0.88, green: 0.87, blue: 0.85)
    
    static let moodJoyful    = Color(red: 0.95, green: 0.82, blue: 0.45)
    static let moodCalm      = Color(red: 0.56, green: 0.68, blue: 0.58)
    static let moodSad       = Color(red: 0.60, green: 0.65, blue: 0.78)
    static let moodAnxious   = Color(red: 0.82, green: 0.62, blue: 0.64)
    static let moodAngry     = Color(red: 0.80, green: 0.45, blue: 0.40)
    static let moodNeutral   = Color(red: 0.75, green: 0.73, blue: 0.70)
}

struct MTheme {
    static let mainGradient = LinearGradient(
        colors: [Color.mCream, Color.mWarmWhite],
        startPoint: .top, endPoint: .bottom
    )
    static let sageGradient = LinearGradient(
        colors: [Color.mSage, Color.mSageDark],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
}


// MARK: - ==================== DATA MODELS ====================

enum Concern: String, CaseIterable, Identifiable, Codable {
    case stress       = "Stress"
    case anxiety      = "Anxiety"
    case sleep        = "Sleep Issues"
    case loneliness   = "Loneliness"
    case selfEsteem   = "Self-Esteem"
    case grief        = "Grief"
    case burnout      = "Burnout"
    case motivation   = "Motivation"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .stress:      return "flame"
        case .anxiety:     return "wind"
        case .sleep:       return "moon.zzz"
        case .loneliness:  return "person.and.background.dotted"
        case .selfEsteem:  return "sparkles"
        case .grief:       return "heart.crack"
        case .burnout:     return "battery.25percent"
        case .motivation:  return "bolt.heart"
        }
    }
    
    var color: Color {
        switch self {
        case .stress:      return .mTerracotta
        case .anxiety:     return .mDustRose
        case .sleep:       return .mLavender
        case .loneliness:  return .mSky
        case .selfEsteem:  return .mSunrise
        case .grief:       return .moodSad
        case .burnout:     return .moodAngry
        case .motivation:  return .mSage
        }
    }
}

enum Mood: String, CaseIterable, Identifiable, Codable {
    case joyful   = "Joyful"
    case calm     = "Calm"
    case neutral  = "Neutral"
    case anxious  = "Anxious"
    case sad      = "Sad"
    case angry    = "Angry"
    
    var id: String { rawValue }
    
    var emoji: String {
        switch self {
        case .joyful:  return "😊"
        case .calm:    return "😌"
        case .neutral: return "😐"
        case .anxious: return "😰"
        case .sad:     return "😢"
        case .angry:   return "😤"
        }
    }
    
    var color: Color {
        switch self {
        case .joyful:  return .moodJoyful
        case .calm:    return .moodCalm
        case .neutral: return .moodNeutral
        case .anxious: return .moodAnxious
        case .sad:     return .moodSad
        case .angry:   return .moodAngry
        }
    }
}

struct JournalEntry: Identifiable, Codable {
    let id: UUID
    let date: Date
    let mood: Mood
    let text: String
    
    init(id: UUID = UUID(), date: Date = Date(), mood: Mood, text: String) {
        self.id = id
        self.date = date
        self.mood = mood
        self.text = text
    }
}

struct ContentCard: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let type: ContentType
    
    enum ContentType: String {
        case breathing  = "Breathing"
        case article    = "Article"
        case exercise   = "Exercise"
        case meditation = "Meditation"
        case tip        = "Quick Tip"
    }
}


// MARK: - ==================== APP STATE ====================

enum AppScreen {
    case landing
    case login
    case concernSelection
    case main
}

class AppState: ObservableObject {
    @Published var currentScreen: AppScreen = .landing
    @Published var userName: String = ""
    @Published var selectedConcerns: Set<Concern> = []
    @Published var journalEntries: [JournalEntry] = []
    @Published var dailyMood: Mood? = nil
    @Published var selectedTab: Int = 0
    
    private let kUserName = "bw_username"
    private let kConcerns = "bw_concerns"
    private let kEntries  = "bw_entries"
    private let kOnboarded = "bw_onboarded"
    
    init() {
        loadData()
    }
    
    func loadData() {
        let defaults = UserDefaults.standard
        if defaults.bool(forKey: kOnboarded) {
            userName = defaults.string(forKey: kUserName) ?? ""
            if let data = defaults.data(forKey: kConcerns),
               let concerns = try? JSONDecoder().decode(Set<Concern>.self, from: data) {
                selectedConcerns = concerns
            }
            if let data = defaults.data(forKey: kEntries),
               let entries = try? JSONDecoder().decode([JournalEntry].self, from: data) {
                journalEntries = entries
            }
            currentScreen = .main
        }
    }
    
    func completeOnboarding() {
        let defaults = UserDefaults.standard
        defaults.set(true, forKey: kOnboarded)
        defaults.set(userName, forKey: kUserName)
        if let data = try? JSONEncoder().encode(selectedConcerns) {
            defaults.set(data, forKey: kConcerns)
        }
        currentScreen = .main
    }
    
    func saveEntry(_ entry: JournalEntry) {
        journalEntries.insert(entry, at: 0)
        if let data = try? JSONEncoder().encode(journalEntries) {
            UserDefaults.standard.set(data, forKey: kEntries)
        }
    }
    
    func logout() {
        let defaults = UserDefaults.standard
        defaults.removeObject(forKey: kOnboarded)
        defaults.removeObject(forKey: kUserName)
        defaults.removeObject(forKey: kConcerns)
        defaults.removeObject(forKey: kEntries)
        userName = ""
        selectedConcerns = []
        journalEntries = []
        dailyMood = nil
        currentScreen = .landing
    }
    
    func tailoredContent() -> [ContentCard] {
        var cards: [ContentCard] = []
        
        for concern in selectedConcerns {
            switch concern {
            case .stress:
                cards.append(ContentCard(title: "4-7-8 Breathing", subtitle: "Calm your nervous system in 3 minutes", icon: "wind", color: .mTerracotta, type: .breathing))
                cards.append(ContentCard(title: "Progressive Muscle Relaxation", subtitle: "Release tension from head to toe", icon: "figure.cooldown", color: .mTerracotta.opacity(0.8), type: .exercise))
                cards.append(ContentCard(title: "Understanding Stress", subtitle: "How cortisol affects your body and mind", icon: "book", color: .mTerracotta.opacity(0.6), type: .article))
            case .anxiety:
                cards.append(ContentCard(title: "Grounding: 5-4-3-2-1", subtitle: "Anchor yourself to the present moment", icon: "hand.raised", color: .mDustRose, type: .exercise))
                cards.append(ContentCard(title: "Box Breathing", subtitle: "Square your breath, steady your mind", icon: "square.dashed", color: .mDustRose.opacity(0.8), type: .breathing))
                cards.append(ContentCard(title: "Anxiety vs. Excitement", subtitle: "Reframe your body's signals", icon: "lightbulb", color: .mDustRose.opacity(0.6), type: .article))
            case .sleep:
                cards.append(ContentCard(title: "Sleep Body Scan", subtitle: "Drift off with this guided relaxation", icon: "moon.stars", color: .mLavender, type: .meditation))
                cards.append(ContentCard(title: "Sleep Hygiene Checklist", subtitle: "Build your ideal wind-down routine", icon: "checklist", color: .mLavender.opacity(0.8), type: .tip))
                cards.append(ContentCard(title: "Why We Dream", subtitle: "The science behind restful sleep", icon: "brain.head.profile", color: .mLavender.opacity(0.6), type: .article))
            case .loneliness:
                cards.append(ContentCard(title: "Loving-Kindness Meditation", subtitle: "Cultivate connection from within", icon: "heart.circle", color: .mSky, type: .meditation))
                cards.append(ContentCard(title: "Small Acts of Connection", subtitle: "Tiny steps toward belonging", icon: "person.2", color: .mSky.opacity(0.8), type: .tip))
            case .selfEsteem:
                cards.append(ContentCard(title: "Mirror Affirmations", subtitle: "Rebuild the way you see yourself", icon: "sparkles", color: .mSunrise, type: .exercise))
                cards.append(ContentCard(title: "Strengths Journal Prompt", subtitle: "What are you proud of today?", icon: "pencil.and.outline", color: .mSunrise.opacity(0.8), type: .tip))
            case .grief:
                cards.append(ContentCard(title: "Honoring Your Loss", subtitle: "Gentle meditation for grief", icon: "leaf", color: .moodSad, type: .meditation))
                cards.append(ContentCard(title: "Waves of Grief", subtitle: "Understanding non-linear healing", icon: "water.waves", color: .moodSad.opacity(0.8), type: .article))
            case .burnout:
                cards.append(ContentCard(title: "Energy Audit", subtitle: "Where is your energy going?", icon: "battery.50percent", color: .moodAngry, type: .exercise))
                cards.append(ContentCard(title: "Permission to Rest", subtitle: "Rest is not laziness — it's recovery", icon: "cup.and.saucer", color: .moodAngry.opacity(0.8), type: .article))
            case .motivation:
                cards.append(ContentCard(title: "Micro-Goals Method", subtitle: "Start impossibly small, build momentum", icon: "target", color: .mSage, type: .tip))
                cards.append(ContentCard(title: "Visualization Walk", subtitle: "See your future self clearly", icon: "eye", color: .mSage.opacity(0.8), type: .meditation))
            }
        }
        return cards
    }
}


// MARK: - ==================== SPEECH RECOGNIZER ====================

class SpeechRecognizer: ObservableObject {
    @Published var transcript: String = ""
    @Published var isRecording: Bool = false
    @Published var errorMessage: String? = nil
    
    private var audioEngine = AVAudioEngine()
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    
    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        SFSpeechRecognizer.requestAuthorization { status in
            DispatchQueue.main.async {
                switch status {
                case .authorized:
                    completion(true)
                default:
                    self.errorMessage = "Speech recognition not authorized"
                    completion(false)
                }
            }
        }
    }
    
    func startRecording() {
        recognitionTask?.cancel()
        recognitionTask = nil
        transcript = ""
        
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            errorMessage = "Audio session error"
            return
        }
        
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let recognitionRequest = recognitionRequest else { return }
        recognitionRequest.shouldReportPartialResults = true
        
        let inputNode = audioEngine.inputNode
        
        recognitionTask = speechRecognizer?.recognitionTask(with: recognitionRequest) { result, error in
            if let result = result {
                DispatchQueue.main.async {
                    self.transcript = result.bestTranscription.formattedString
                }
            }
            if error != nil {
                self.stopRecording()
            }
        }
        
        let format = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
            recognitionRequest.append(buffer)
        }
        
        do {
            audioEngine.prepare()
            try audioEngine.start()
            DispatchQueue.main.async {
                self.isRecording = true
            }
        } catch {
            errorMessage = "Could not start audio engine"
        }
    }
    
    func stopRecording() {
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()
        recognitionTask = nil
        recognitionRequest = nil
        DispatchQueue.main.async {
            self.isRecording = false
        }
    }
}


// MARK: - ==================== ROOT VIEW ====================

struct RootView: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        ZStack {
            switch appState.currentScreen {
            case .landing:
                LandingView()
                    .transition(.opacity.combined(with: .move(edge: .leading)))
            case .login:
                LoginView()
                    .transition(.opacity.combined(with: .move(edge: .trailing)))
            case .concernSelection:
                ConcernSelectionView()
                    .transition(.opacity.combined(with: .move(edge: .trailing)))
            case .main:
                MainTabView()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.5), value: appState.currentScreen)
    }
}


// MARK: - ==================== LANDING VIEW ====================

struct LandingView: View {
    @EnvironmentObject var appState: AppState
    @State private var showContent = false
    @State private var breatheScale: CGFloat = 1.0
    
    var body: some View {
        ZStack {
            Color.mCream.ignoresSafeArea()
            
            GeometryReader { geo in
                Circle()
                    .fill(Color.mSageLight.opacity(0.4))
                    .frame(width: 300, height: 300)
                    .blur(radius: 60)
                    .offset(x: -80, y: -100)
                
                Circle()
                    .fill(Color.mLavender.opacity(0.2))
                    .frame(width: 250, height: 250)
                    .blur(radius: 50)
                    .offset(x: geo.size.width - 150, y: geo.size.height - 350)
                
                Circle()
                    .fill(Color.mDustRose.opacity(0.15))
                    .frame(width: 200, height: 200)
                    .blur(radius: 40)
                    .offset(x: 50, y: geo.size.height - 200)
            }
            
            VStack(spacing: 40) {
                Spacer()
                
                ZStack {
                    Circle()
                        .fill(Color.mSage.opacity(0.1))
                        .frame(width: 180, height: 180)
                        .scaleEffect(breatheScale)
                    
                    Circle()
                        .fill(Color.mSage.opacity(0.15))
                        .frame(width: 140, height: 140)
                        .scaleEffect(breatheScale * 0.95)
                    
                    Circle()
                        .fill(Color.mSage.opacity(0.25))
                        .frame(width: 100, height: 100)
                        .scaleEffect(breatheScale * 0.9)
                    
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.mSageDark)
                }
                .onAppear {
                    withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) {
                        breatheScale = 1.15
                    }
                }
                
                VStack(spacing: 12) {
                    Text("BeingWell")
                        .font(.system(size: 42, weight: .light, design: .serif))
                        .foregroundColor(.mCharcoal)
                    
                    Text("Your safe space for\nmental wellbeing")
                        .font(.system(size: 17, weight: .regular, design: .rounded))
                        .foregroundColor(.mGray)
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                }
                .opacity(showContent ? 1 : 0)
                .offset(y: showContent ? 0 : 20)
                
                Spacer()
                
                Button {
                    withAnimation { appState.currentScreen = .login }
                } label: {
                    Text("Begin Your Journey")
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            Capsule().fill(MTheme.sageGradient)
                        )
                        .shadow(color: .mSage.opacity(0.3), radius: 15, y: 8)
                }
                .padding(.horizontal, 40)
                .opacity(showContent ? 1 : 0)
                .offset(y: showContent ? 0 : 30)
                
                Text("breathe · reflect · grow")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(.mGray.opacity(0.6))
                    .tracking(3)
                    .opacity(showContent ? 1 : 0)
                
                Spacer().frame(height: 40)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.0).delay(0.3)) {
                showContent = true
            }
        }
    }
}


// MARK: - ==================== LOGIN VIEW ====================

struct LoginView: View {
    @EnvironmentObject var appState: AppState
    @State private var name: String = ""
    @FocusState private var nameFieldFocused: Bool
    @State private var showContent = false
    
    var body: some View {
        ZStack {
            Color.mCream.ignoresSafeArea()
            
            VStack(spacing: 0) {
                HStack {
                    Button {
                        withAnimation { appState.currentScreen = .landing }
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.mCharcoal)
                            .padding(12)
                    }
                    Spacer()
                }
                .padding(.horizontal, 20)
                
                Spacer()
                
                VStack(spacing: 32) {
                    ZStack {
                        Circle()
                            .fill(Color.mSageLight.opacity(0.5))
                            .frame(width: 90, height: 90)
                        
                        Image(systemName: "hand.wave.fill")
                            .font(.system(size: 36))
                            .foregroundColor(.mSageDark)
                    }
                    
                    VStack(spacing: 8) {
                        Text("Hello there")
                            .font(.system(size: 32, weight: .light, design: .serif))
                            .foregroundColor(.mCharcoal)
                        
                        Text("What should we call you?")
                            .font(.system(size: 16, weight: .regular, design: .rounded))
                            .foregroundColor(.mGray)
                    }
                    
                    VStack(spacing: 8) {
                        TextField("Your name", text: $name)
                            .font(.system(size: 20, weight: .medium, design: .rounded))
                            .foregroundColor(.mCharcoal)
                            .multilineTextAlignment(.center)
                            .padding(.vertical, 16)
                            .padding(.horizontal, 24)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.white)
                                    .shadow(color: .black.opacity(0.04), radius: 10, y: 4)
                            )
                            .focused($nameFieldFocused)
                            .submitLabel(.continue)
                            .onSubmit { proceed() }
                        
                        if name.count > 0 && name.count < 2 {
                            Text("At least 2 characters")
                                .font(.system(size: 13, design: .rounded))
                                .foregroundColor(.mDustRose)
                        }
                    }
                    .padding(.horizontal, 40)
                }
                .opacity(showContent ? 1 : 0)
                .offset(y: showContent ? 0 : 20)
                
                Spacer()
                
                Button { proceed() } label: {
                    Text("Continue")
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            Capsule()
                                .fill(name.count >= 2 ? Color.mSage : Color.mLightGray)
                        )
                        .shadow(color: name.count >= 2 ? .mSage.opacity(0.3) : .clear, radius: 15, y: 8)
                }
                .disabled(name.count < 2)
                .padding(.horizontal, 40)
                .padding(.bottom, 50)
                .opacity(showContent ? 1 : 0)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6).delay(0.2)) {
                showContent = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                nameFieldFocused = true
            }
        }
    }
    
    private func proceed() {
        guard name.count >= 2 else { return }
        appState.userName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        withAnimation { appState.currentScreen = .concernSelection }
    }
}


// MARK: - ==================== CONCERN SELECTION VIEW ====================

struct ConcernSelectionView: View {
    @EnvironmentObject var appState: AppState
    @State private var showContent = false
    
    let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]
    
    var body: some View {
        ZStack {
            Color.mCream.ignoresSafeArea()
            
            VStack(spacing: 0) {
                HStack {
                    Button {
                        withAnimation { appState.currentScreen = .login }
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.mCharcoal)
                            .padding(12)
                    }
                    Spacer()
                    
                    Text("\(appState.selectedConcerns.count) selected")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(.mGray)
                        .padding(.trailing, 20)
                }
                .padding(.horizontal, 20)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 28) {
                        VStack(spacing: 8) {
                            Text("What brings you here,\n\(appState.userName)?")
                                .font(.system(size: 28, weight: .light, design: .serif))
                                .foregroundColor(.mCharcoal)
                                .multilineTextAlignment(.center)
                            
                            Text("Choose all that apply — we'll personalize\nyour experience")
                                .font(.system(size: 15, weight: .regular, design: .rounded))
                                .foregroundColor(.mGray)
                                .multilineTextAlignment(.center)
                                .lineSpacing(2)
                        }
                        .padding(.top, 16)
                        
                        LazyVGrid(columns: columns, spacing: 14) {
                            ForEach(Concern.allCases) { concern in
                                ConcernCard(
                                    concern: concern,
                                    isSelected: appState.selectedConcerns.contains(concern)
                                ) {
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                        if appState.selectedConcerns.contains(concern) {
                                            appState.selectedConcerns.remove(concern)
                                        } else {
                                            appState.selectedConcerns.insert(concern)
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.bottom, 120)
                }
                .opacity(showContent ? 1 : 0)
                .offset(y: showContent ? 0 : 20)
            }
            
            VStack {
                Spacer()
                
                Button {
                    appState.completeOnboarding()
                } label: {
                    Text("Let's Get Started")
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            Capsule()
                                .fill(!appState.selectedConcerns.isEmpty ? Color.mSage : Color.mLightGray)
                        )
                        .shadow(color: !appState.selectedConcerns.isEmpty ? .mSage.opacity(0.3) : .clear, radius: 15, y: 8)
                }
                .disabled(appState.selectedConcerns.isEmpty)
                .padding(.horizontal, 40)
                .padding(.bottom, 30)
                .background(
                    LinearGradient(colors: [.mCream.opacity(0), .mCream], startPoint: .top, endPoint: .center)
                        .frame(height: 120)
                        .allowsHitTesting(false)
                )
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6).delay(0.2)) {
                showContent = true
            }
        }
    }
}

struct ConcernCard: View {
    let concern: Concern
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(isSelected ? concern.color.opacity(0.2) : Color.mLightGray.opacity(0.4))
                        .frame(width: 52, height: 52)
                    
                    Image(systemName: concern.icon)
                        .font(.system(size: 22))
                        .foregroundColor(isSelected ? concern.color : .mGray)
                }
                
                Text(concern.rawValue)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(isSelected ? .mCharcoal : .mGray)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(isSelected ? Color.white : Color.white.opacity(0.6))
                    .shadow(color: isSelected ? concern.color.opacity(0.15) : .black.opacity(0.03), radius: isSelected ? 12 : 6, y: isSelected ? 4 : 2)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(isSelected ? concern.color.opacity(0.4) : .clear, lineWidth: 1.5)
            )
            .scaleEffect(isSelected ? 1.02 : 1.0)
        }
        .buttonStyle(.plain)
    }
}


// MARK: - ==================== MAIN TAB VIEW ====================

struct MainTabView: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $appState.selectedTab) {
                HomeView()
                    .tag(0)
                JournalView()
                    .tag(1)
                ProfileView()
                    .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            
            CustomTabBar(selectedTab: $appState.selectedTab)
        }
        .ignoresSafeArea(.keyboard)
    }
}

struct CustomTabBar: View {
    @Binding var selectedTab: Int
    
    private let tabs: [(icon: String, label: String)] = [
        ("house.fill", "Home"),
        ("book.fill", "Journal"),
        ("person.fill", "Profile")
    ]
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<tabs.count, id: \.self) { index in
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedTab = index
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tabs[index].icon)
                            .font(.system(size: 20, weight: selectedTab == index ? .semibold : .regular))
                            .foregroundColor(selectedTab == index ? .mSageDark : .mGray)
                            .scaleEffect(selectedTab == index ? 1.1 : 1.0)
                        
                        Text(tabs[index].label)
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                            .foregroundColor(selectedTab == index ? .mSageDark : .mGray)
                        
                        Circle()
                            .fill(selectedTab == index ? Color.mSage : .clear)
                            .frame(width: 4, height: 4)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 12)
                    .padding(.bottom, 8)
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.06), radius: 20, y: -5)
                .ignoresSafeArea()
        )
    }
}


// MARK: - ==================== HOME VIEW ====================

struct HomeView: View {
    @EnvironmentObject var appState: AppState
    @State private var showContent = false
    
    var body: some View {
        ZStack {
            Color.mCream.ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(greeting())
                            .font(.system(size: 15, weight: .medium, design: .rounded))
                            .foregroundColor(.mGray)
                        
                        Text("Hi, \(appState.userName)")
                            .font(.system(size: 30, weight: .light, design: .serif))
                            .foregroundColor(.mCharcoal)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 60)
                    
                    if appState.dailyMood == nil {
                        DailyCheckInCard()
                            .padding(.horizontal, 20)
                    } else {
                        HStack(spacing: 12) {
                            Text(appState.dailyMood!.emoji)
                                .font(.system(size: 28))
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Today you're feeling")
                                    .font(.system(size: 13, weight: .regular, design: .rounded))
                                    .foregroundColor(.mGray)
                                Text(appState.dailyMood!.rawValue)
                                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                                    .foregroundColor(.mCharcoal)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.mSage)
                                .font(.system(size: 22))
                        }
                        .padding(20)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.white)
                                .shadow(color: .black.opacity(0.04), radius: 10, y: 4)
                        )
                        .padding(.horizontal, 20)
                    }
                    
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text("Tailored For You")
                                .font(.system(size: 20, weight: .semibold, design: .serif))
                                .foregroundColor(.mCharcoal)
                            
                            Spacer()
                            
                            Text("\(appState.selectedConcerns.count) focus areas")
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundColor(.mGray)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 4)
                                .background(Capsule().fill(Color.mSageLight.opacity(0.5)))
                        }
                        .padding(.horizontal, 24)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(Array(appState.selectedConcerns)) { concern in
                                    HStack(spacing: 6) {
                                        Image(systemName: concern.icon)
                                            .font(.system(size: 12))
                                        Text(concern.rawValue)
                                            .font(.system(size: 13, weight: .medium, design: .rounded))
                                    }
                                    .foregroundColor(concern.color)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(
                                        Capsule().fill(concern.color.opacity(0.12))
                                    )
                                }
                            }
                            .padding(.horizontal, 24)
                        }
                        
                        ForEach(appState.tailoredContent()) { card in
                            ContentCardView(card: card)
                                .padding(.horizontal, 20)
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Quick Actions")
                            .font(.system(size: 20, weight: .semibold, design: .serif))
                            .foregroundColor(.mCharcoal)
                            .padding(.horizontal, 24)
                        
                        HStack(spacing: 14) {
                            QuickActionButton(icon: "pencil.line", label: "Journal", color: .mSunrise) {
                                appState.selectedTab = 1
                            }
                            QuickActionButton(icon: "wind", label: "Breathe", color: .mSky) { }
                            QuickActionButton(icon: "headphones", label: "Listen", color: .mLavender) { }
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    Spacer().frame(height: 100)
                }
                .opacity(showContent ? 1 : 0)
                .offset(y: showContent ? 0 : 15)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) {
                showContent = true
            }
        }
    }
    
    private func greeting() -> String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        case 17..<21: return "Good evening"
        default: return "Good night"
        }
    }
}

struct DailyCheckInCard: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        VStack(spacing: 16) {
            Text("How are you feeling today?")
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .foregroundColor(.mCharcoal)
            
            HStack(spacing: 10) {
                ForEach(Mood.allCases) { mood in
                    Button {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                            appState.dailyMood = mood
                        }
                    } label: {
                        VStack(spacing: 4) {
                            Text(mood.emoji)
                                .font(.system(size: 28))
                            Text(mood.rawValue)
                                .font(.system(size: 10, weight: .medium, design: .rounded))
                                .foregroundColor(.mGray)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(mood.color.opacity(0.1))
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.04), radius: 12, y: 5)
        )
    }
}

struct ContentCardView: View {
    let card: ContentCard
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(card.color.opacity(0.12))
                    .frame(width: 56, height: 56)
                
                Image(systemName: card.icon)
                    .font(.system(size: 22))
                    .foregroundColor(card.color)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(card.type.rawValue.uppercased())
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundColor(card.color)
                        .tracking(1)
                    Spacer()
                }
                
                Text(card.title)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(.mCharcoal)
                
                Text(card.subtitle)
                    .font(.system(size: 13, weight: .regular, design: .rounded))
                    .foregroundColor(.mGray)
                    .lineLimit(2)
            }
            
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.mLightGray)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.03), radius: 8, y: 3)
        )
    }
}

struct QuickActionButton: View {
    let icon: String
    let label: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.12))
                        .frame(width: 52, height: 52)
                    
                    Image(systemName: icon)
                        .font(.system(size: 20))
                        .foregroundColor(color)
                }
                
                Text(label)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(.mCharcoal)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white)
                    .shadow(color: .black.opacity(0.03), radius: 8, y: 3)
            )
        }
        .buttonStyle(.plain)
    }
}


// MARK: - ==================== JOURNAL VIEW ====================

struct JournalView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var speechRecognizer = SpeechRecognizer()
    
    @State private var selectedMood: Mood? = nil
    @State private var journalText: String = ""
    @State private var showCalendar: Bool = false
    @State private var showSaved: Bool = false
    @State private var selectedDate: Date = Date()
    
    var body: some View {
        ZStack {
            Color.mCream.ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Journal")
                                .font(.system(size: 30, weight: .light, design: .serif))
                                .foregroundColor(.mCharcoal)
                            Text(Date(), format: .dateTime.weekday(.wide).month(.wide).day())
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundColor(.mGray)
                        }
                        
                        Spacer()
                        
                        Button {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                showCalendar.toggle()
                            }
                        } label: {
                            ZStack {
                                Circle()
                                    .fill(showCalendar ? Color.mSage.opacity(0.15) : Color.white)
                                    .frame(width: 44, height: 44)
                                    .shadow(color: .black.opacity(0.04), radius: 6, y: 2)
                                
                                Image(systemName: "calendar")
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(showCalendar ? .mSageDark : .mGray)
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 60)
                    
                    if showCalendar {
                        CalendarLogView(selectedDate: $selectedDate)
                            .padding(.horizontal, 20)
                            .transition(.opacity.combined(with: .move(edge: .top)))
                        
                        let dateEntries = entriesForDate(selectedDate)
                        if dateEntries.isEmpty {
                            VStack(spacing: 8) {
                                Image(systemName: "doc.text")
                                    .font(.system(size: 28))
                                    .foregroundColor(.mLightGray)
                                Text("No entries for this date")
                                    .font(.system(size: 14, weight: .medium, design: .rounded))
                                    .foregroundColor(.mGray)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 30)
                        } else {
                            ForEach(dateEntries) { entry in
                                JournalEntryCard(entry: entry)
                                    .padding(.horizontal, 20)
                            }
                        }
                    } else {
                        VStack(alignment: .leading, spacing: 20) {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("How are you feeling?")
                                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                                    .foregroundColor(.mCharcoal)
                                    .padding(.horizontal, 24)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 12) {
                                        ForEach(Mood.allCases) { mood in
                                            MoodPill(mood: mood, isSelected: selectedMood == mood) {
                                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                                    selectedMood = mood
                                                }
                                            }
                                        }
                                    }
                                    .padding(.horizontal, 24)
                                }
                            }
                            
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text("What's on your mind?")
                                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                                        .foregroundColor(.mCharcoal)
                                    
                                    Spacer()
                                    
                                    Button {
                                        if speechRecognizer.isRecording {
                                            speechRecognizer.stopRecording()
                                            if !speechRecognizer.transcript.isEmpty {
                                                journalText += (journalText.isEmpty ? "" : " ") + speechRecognizer.transcript
                                            }
                                        } else {
                                            speechRecognizer.requestAuthorization { authorized in
                                                if authorized {
                                                    speechRecognizer.startRecording()
                                                }
                                            }
                                        }
                                    } label: {
                                        HStack(spacing: 6) {
                                            Image(systemName: speechRecognizer.isRecording ? "stop.circle.fill" : "mic.fill")
                                                .font(.system(size: 14))
                                            Text(speechRecognizer.isRecording ? "Stop" : "Speak")
                                                .font(.system(size: 13, weight: .medium, design: .rounded))
                                        }
                                        .foregroundColor(speechRecognizer.isRecording ? .mTerracotta : .mSageDark)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .background(
                                            Capsule()
                                                .fill(speechRecognizer.isRecording ? Color.mTerracotta.opacity(0.1) : Color.mSageLight.opacity(0.5))
                                        )
                                    }
                                }
                                .padding(.horizontal, 24)
                                
                                if speechRecognizer.isRecording && !speechRecognizer.transcript.isEmpty {
                                    HStack(spacing: 8) {
                                        Circle()
                                            .fill(Color.mTerracotta)
                                            .frame(width: 8, height: 8)
                                        
                                        Text(speechRecognizer.transcript)
                                            .font(.system(size: 14, weight: .regular, design: .rounded))
                                            .foregroundColor(.mTerracotta)
                                            .italic()
                                    }
                                    .padding(.horizontal, 24)
                                }
                                
                                ZStack(alignment: .topLeading) {
                                    if journalText.isEmpty {
                                        Text("Write freely... this is your safe space")
                                            .font(.system(size: 16, design: .rounded))
                                            .foregroundColor(.mLightGray)
                                            .padding(.horizontal, 20)
                                            .padding(.vertical, 16)
                                    }
                                    
                                    TextEditor(text: $journalText)
                                        .font(.system(size: 16, design: .rounded))
                                        .foregroundColor(.mCharcoal)
                                        .scrollContentBackground(.hidden)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .frame(minHeight: 180)
                                }
                                .background(
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(Color.white)
                                        .shadow(color: .black.opacity(0.04), radius: 10, y: 4)
                                )
                                .padding(.horizontal, 20)
                                
                                HStack {
                                    Spacer()
                                    Text("\(journalText.split(separator: " ").count) words")
                                        .font(.system(size: 12, weight: .medium, design: .rounded))
                                        .foregroundColor(.mLightGray)
                                        .padding(.trailing, 28)
                                }
                            }
                            
                            Button {
                                saveEntry()
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: showSaved ? "checkmark" : "square.and.arrow.down")
                                        .font(.system(size: 16, weight: .semibold))
                                    Text(showSaved ? "Saved!" : "Save Entry")
                                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 18)
                                .background(
                                    Capsule()
                                        .fill(canSave ? Color.mSage : Color.mLightGray)
                                )
                                .shadow(color: canSave ? .mSage.opacity(0.3) : .clear, radius: 15, y: 8)
                            }
                            .disabled(!canSave)
                            .padding(.horizontal, 40)
                            .padding(.top, 8)
                        }
                        
                        if !appState.journalEntries.isEmpty {
                            VStack(alignment: .leading, spacing: 14) {
                                Text("Recent Entries")
                                    .font(.system(size: 20, weight: .semibold, design: .serif))
                                    .foregroundColor(.mCharcoal)
                                    .padding(.horizontal, 24)
                                
                                ForEach(appState.journalEntries.prefix(5)) { entry in
                                    JournalEntryCard(entry: entry)
                                        .padding(.horizontal, 20)
                                }
                            }
                            .padding(.top, 8)
                        }
                    }
                    
                    Spacer().frame(height: 100)
                }
            }
        }
    }
    
    private var canSave: Bool {
        selectedMood != nil && !journalText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    private func saveEntry() {
        guard let mood = selectedMood else { return }
        let entry = JournalEntry(mood: mood, text: journalText.trimmingCharacters(in: .whitespacesAndNewlines))
        appState.saveEntry(entry)
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            showSaved = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation {
                showSaved = false
                selectedMood = nil
                journalText = ""
            }
        }
    }
    
    private func entriesForDate(_ date: Date) -> [JournalEntry] {
        appState.journalEntries.filter { Calendar.current.isDate($0.date, inSameDayAs: date) }
    }
}

struct MoodPill: View {
    let mood: Mood
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(mood.emoji)
                    .font(.system(size: 20))
                Text(mood.rawValue)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(isSelected ? .white : .mCharcoal)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                Capsule()
                    .fill(isSelected ? mood.color : Color.white)
                    .shadow(color: isSelected ? mood.color.opacity(0.3) : .black.opacity(0.04), radius: isSelected ? 8 : 4, y: 2)
            )
        }
        .buttonStyle(.plain)
    }
}

struct JournalEntryCard: View {
    let entry: JournalEntry
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(entry.mood.emoji)
                    .font(.system(size: 24))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.mood.rawValue)
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(.mCharcoal)
                    Text(entry.date, format: .dateTime.month(.abbreviated).day().hour().minute())
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(.mGray)
                }
                
                Spacer()
                
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        isExpanded.toggle()
                    }
                } label: {
                    Image(systemName: "chevron.down")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.mGray)
                        .rotationEffect(.degrees(isExpanded ? 180 : 0))
                }
            }
            
            Text(entry.text)
                .font(.system(size: 15, weight: .regular, design: .rounded))
                .foregroundColor(.mCharcoal.opacity(0.8))
                .lineLimit(isExpanded ? nil : 2)
                .lineSpacing(4)
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.03), radius: 8, y: 3)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(entry.mood.color.opacity(0.15), lineWidth: 1)
        )
    }
}


// MARK: - ==================== CALENDAR LOG VIEW ====================

struct CalendarLogView: View {
    @EnvironmentObject var appState: AppState
    @Binding var selectedDate: Date
    @State private var currentMonth: Date = Date()
    
    private let calendar = Calendar.current
    private let daysOfWeek = ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Button {
                    withAnimation { shiftMonth(-1) }
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.mCharcoal)
                        .padding(8)
                }
                
                Spacer()
                
                Text(currentMonth, format: .dateTime.month(.wide).year())
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .foregroundColor(.mCharcoal)
                
                Spacer()
                
                Button {
                    withAnimation { shiftMonth(1) }
                } label: {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.mCharcoal)
                        .padding(8)
                }
            }
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                ForEach(daysOfWeek, id: \.self) { day in
                    Text(day)
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(.mGray)
                        .frame(maxWidth: .infinity)
                }
            }
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                ForEach(daysInMonth(), id: \.self) { dateWrapper in
                    if let date = dateWrapper.date {
                        CalendarDayCell(
                            date: date,
                            isSelected: calendar.isDate(date, inSameDayAs: selectedDate),
                            isToday: calendar.isDateInToday(date),
                            mood: moodForDate(date)
                        )
                        .onTapGesture {
                            withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                                selectedDate = date
                            }
                        }
                    } else {
                        Text("")
                            .frame(maxWidth: .infinity, minHeight: 40)
                    }
                }
            }
            
            HStack(spacing: 16) {
                ForEach(Mood.allCases.prefix(4)) { mood in
                    HStack(spacing: 4) {
                        Circle()
                            .fill(mood.color)
                            .frame(width: 8, height: 8)
                        Text(mood.rawValue)
                            .font(.system(size: 10, weight: .medium, design: .rounded))
                            .foregroundColor(.mGray)
                    }
                }
            }
            .padding(.top, 4)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.04), radius: 12, y: 5)
        )
    }
    
    private func shiftMonth(_ value: Int) {
        if let newMonth = calendar.date(byAdding: .month, value: value, to: currentMonth) {
            currentMonth = newMonth
        }
    }
    
    private func daysInMonth() -> [OptionalDate] {
        let range = calendar.range(of: .day, in: .month, for: currentMonth)!
        let firstDay = calendar.date(from: calendar.dateComponents([.year, .month], from: currentMonth))!
        let firstWeekday = calendar.component(.weekday, from: firstDay) - 1
        
        var days: [OptionalDate] = []
        for _ in 0..<firstWeekday {
            days.append(OptionalDate(date: nil, index: days.count))
        }
        for day in range {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: firstDay) {
                days.append(OptionalDate(date: date, index: days.count))
            }
        }
        while days.count % 7 != 0 {
            days.append(OptionalDate(date: nil, index: days.count))
        }
        
        return days
    }
    
    private func moodForDate(_ date: Date) -> Mood? {
        appState.journalEntries.first(where: { calendar.isDate($0.date, inSameDayAs: date) })?.mood
    }
}

/// Wrapper to make optional dates Hashable for ForEach
struct OptionalDate: Hashable, Identifiable {
    let date: Date?
    let index: Int
    var id: Int { index }
}

struct CalendarDayCell: View {
    let date: Date
    let isSelected: Bool
    let isToday: Bool
    let mood: Mood?
    
    var body: some View {
        ZStack {
            if isSelected {
                Circle()
                    .fill(Color.mSage.opacity(0.15))
                    .frame(width: 40, height: 40)
            }
            
            VStack(spacing: 2) {
                Text("\(Calendar.current.component(.day, from: date))")
                    .font(.system(size: 14, weight: isToday ? .bold : .regular, design: .rounded))
                    .foregroundColor(isSelected ? .mSageDark : isToday ? .mSageDark : .mCharcoal)
                
                if let mood = mood {
                    Circle()
                        .fill(mood.color)
                        .frame(width: 6, height: 6)
                } else {
                    Circle()
                        .fill(Color.clear)
                        .frame(width: 6, height: 6)
                }
            }
        }
        .frame(maxWidth: .infinity, minHeight: 40)
    }
}


// MARK: - ==================== PROFILE VIEW ====================

struct ProfileView: View {
    @EnvironmentObject var appState: AppState
    @State private var showLogoutConfirm = false
    
    var body: some View {
        ZStack {
            Color.mCream.ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 28) {
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(MTheme.sageGradient)
                                .frame(width: 90, height: 90)
                            
                            Text(String(appState.userName.prefix(1)).uppercased())
                                .font(.system(size: 36, weight: .light, design: .serif))
                                .foregroundColor(.white)
                        }
                        
                        Text(appState.userName)
                            .font(.system(size: 26, weight: .light, design: .serif))
                            .foregroundColor(.mCharcoal)
                        
                        Text("Member since \(Date(), format: .dateTime.month(.wide).year())")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundColor(.mGray)
                    }
                    .padding(.top, 70)
                    
                    HStack(spacing: 16) {
                        StatBox(value: "\(appState.journalEntries.count)", label: "Entries", icon: "pencil.line", color: .mSunrise)
                        StatBox(value: "\(streakCount())", label: "Day Streak", icon: "flame.fill", color: .mTerracotta)
                        StatBox(value: "\(appState.selectedConcerns.count)", label: "Focus Areas", icon: "target", color: .mSage)
                    }
                    .padding(.horizontal, 20)
                    
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Your Focus Areas")
                            .font(.system(size: 18, weight: .semibold, design: .serif))
                            .foregroundColor(.mCharcoal)
                            .padding(.horizontal, 24)
                        
                        // Using simple wrapping HStack instead of custom Layout
                        WrappingHStack(items: Array(appState.selectedConcerns)) { concern in
                            HStack(spacing: 6) {
                                Image(systemName: concern.icon)
                                    .font(.system(size: 13))
                                Text(concern.rawValue)
                                    .font(.system(size: 14, weight: .medium, design: .rounded))
                            }
                            .foregroundColor(concern.color)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(
                                Capsule()
                                    .fill(concern.color.opacity(0.1))
                                    .overlay(
                                        Capsule()
                                            .stroke(concern.color.opacity(0.2), lineWidth: 1)
                                    )
                            )
                        }
                        .padding(.horizontal, 24)
                    }
                    
                    if !appState.journalEntries.isEmpty {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("Mood Overview")
                                .font(.system(size: 18, weight: .semibold, design: .serif))
                                .foregroundColor(.mCharcoal)
                                .padding(.horizontal, 24)
                            
                            VStack(spacing: 10) {
                                ForEach(Mood.allCases) { mood in
                                    let count = appState.journalEntries.filter { $0.mood == mood }.count
                                    if count > 0 {
                                        MoodBarRow(mood: mood, count: count, total: appState.journalEntries.count)
                                    }
                                }
                            }
                            .padding(20)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color.white)
                                    .shadow(color: .black.opacity(0.03), radius: 8, y: 3)
                            )
                            .padding(.horizontal, 20)
                        }
                    }
                    
                    VStack(spacing: 2) {
                        ProfileRow(icon: "bell", label: "Reminders", color: .mSunrise)
                        ProfileRow(icon: "lock.shield", label: "Privacy", color: .mSky)
                        ProfileRow(icon: "questionmark.circle", label: "Help & Support", color: .mLavender)
                        ProfileRow(icon: "info.circle", label: "About BeingWell", color: .mSage)
                    }
                    .padding(.horizontal, 20)
                    
                    Button {
                        showLogoutConfirm = true
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "arrow.right.square")
                                .font(.system(size: 16))
                            Text("Sign Out")
                                .font(.system(size: 16, weight: .medium, design: .rounded))
                        }
                        .foregroundColor(.mDustRose)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.mDustRose.opacity(0.08))
                        )
                    }
                    .padding(.horizontal, 20)
                    .alert("Sign Out", isPresented: $showLogoutConfirm) {
                        Button("Cancel", role: .cancel) { }
                        Button("Sign Out", role: .destructive) {
                            appState.logout()
                        }
                    } message: {
                        Text("This will reset all your data. Are you sure?")
                    }
                    
                    Spacer().frame(height: 100)
                }
            }
        }
    }
    
    private func streakCount() -> Int {
        let calendar = Calendar.current
        var streak = 0
        var checkDate = Date()
        
        for _ in 0..<365 {
            let hasEntry = appState.journalEntries.contains { calendar.isDate($0.date, inSameDayAs: checkDate) }
            if hasEntry {
                streak += 1
                checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate) ?? checkDate
            } else {
                break
            }
        }
        return streak
    }
}

struct StatBox: View {
    let value: String
    let label: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(.mCharcoal)
            
            Text(label)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundColor(.mGray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.03), radius: 8, y: 3)
        )
    }
}

struct MoodBarRow: View {
    let mood: Mood
    let count: Int
    let total: Int
    
    var body: some View {
        HStack(spacing: 12) {
            Text(mood.emoji)
                .font(.system(size: 18))
                .frame(width: 30)
            
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.mLightGray.opacity(0.4))
                    
                    RoundedRectangle(cornerRadius: 6)
                        .fill(mood.color.opacity(0.6))
                        .frame(width: max(geo.size.width * CGFloat(count) / CGFloat(total), 20))
                }
            }
            .frame(height: 20)
            
            Text("\(count)")
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundColor(.mCharcoal)
                .frame(width: 24, alignment: .trailing)
        }
    }
}

struct ProfileRow: View {
    let icon: String
    let label: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(color.opacity(0.1))
                    .frame(width: 36, height: 36)
                
                Image(systemName: icon)
                    .font(.system(size: 15))
                    .foregroundColor(color)
            }
            
            Text(label)
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundColor(.mCharcoal)
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.mLightGray)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
        )
    }
}


// MARK: - ==================== WRAPPING HSTACK ====================
// Simple alternative to FlowLayout that works on all iOS 16+ versions

struct WrappingHStack<Item: Identifiable, Content: View>: View {
    let items: [Item]
    let content: (Item) -> Content
    
    @State private var totalHeight: CGFloat = .zero
    
    var body: some View {
        GeometryReader { geometry in
            self.generateContent(in: geometry)
        }
        .frame(height: totalHeight)
    }
    
    private func generateContent(in geometry: GeometryProxy) -> some View {
        var width = CGFloat.zero
        var height = CGFloat.zero
        
        return ZStack(alignment: .topLeading) {
            ForEach(items) { item in
                content(item)
                    .padding(.trailing, 8)
                    .padding(.bottom, 8)
                    .alignmentGuide(.leading) { dimension in
                        if abs(width - dimension.width) > geometry.size.width {
                            width = 0
                            height -= dimension.height
                        }
                        let result = width
                        if item.id as AnyHashable == items.last?.id as AnyHashable {
                            width = 0
                        } else {
                            width -= dimension.width
                        }
                        return result
                    }
                    .alignmentGuide(.top) { _ in
                        let result = height
                        if item.id as AnyHashable == items.last?.id as AnyHashable {
                            height = 0
                        }
                        return result
                    }
            }
        }
        .background(viewHeightReader($totalHeight))
    }
    
    private func viewHeightReader(_ binding: Binding<CGFloat>) -> some View {
        GeometryReader { geometry -> Color in
            DispatchQueue.main.async {
                binding.wrappedValue = geometry.size.height
            }
            return Color.clear
        }
    }
}

