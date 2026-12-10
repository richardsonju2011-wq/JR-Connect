
import SwiftUI
import Charts
import LocalAuthentication

@main
struct JRConnectApp: App {
    var body: some Scene {
        WindowGroup {
            JRLockView()
        }
    }
}

struct JRDevice: Identifiable {
    let id = UUID()
    let name: String
    let model: String
    let icon: String
    let battery: Int
    let cpu: Int
    let ram: Int
    let online: Bool
    var memoryGiB: Double { name.contains("ThinkPad") ? 8 : 4 }
    var storageGiB: Double { name.contains("ThinkPad") ? 256 : 64 }
    var cores: Int { 8 }
}

struct ContentView: View {
    @AppStorage("appearance") private var appearance = 0
    @AppStorage("glassIntensity") private var glassIntensity = 0.65
    @AppStorage("productionPreview") private var productionPreview = false
    @AppStorage("faceLock") private var faceLock = false
    @State private var logoTaps = 0
    @State private var modeNotice = false
    @State private var securityNotice = false
    @State private var securityMessage = ""
    @State private var showPairing = false
    @AppStorage("accent") private var accent = 0
    private var accentColor: Color { JRPalette.color(accent) }

    private static let demoDevices = [
        JRDevice(
            name: "JR Chromebook 01",
            model: "Obiwan • ARM64",
            icon: "laptopcomputer",
            battery: 87,
            cpu: 12,
            ram: 38,
            online: true
        ),
        JRDevice(name: "JR Chromebook 02", model: "Demo • ARM64", icon: "laptopcomputer", battery: 72, cpu: 19, ram: 51, online: true),
        JRDevice(name: "JR Chromebook 03", model: "Demo • ARM64", icon: "laptopcomputer", battery: 96, cpu: 8, ram: 32, online: true),
        JRDevice(name: "JR Chromebook 04", model: "Demo • ARM64", icon: "laptopcomputer", battery: 48, cpu: 31, ram: 62, online: true),
        JRDevice(
            name: "JR ThinkPad",
            model: "X13 • x86-64",
            icon: "laptopcomputer",
            battery: 64,
            cpu: 24,
            ram: 46,
            online: true
        )
    ]

    private var devices: [JRDevice] { Self.demoDevices }

    var body: some View {
        TabView {
            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        VStack(alignment: .leading, spacing: 8) {
                            JRLogo().frame(width: 64, height: 64)

                            Text("JR Connect")
                                .font(.largeTitle.bold())

                            Text("Your devices. Anywhere.")
                                .foregroundStyle(.secondary)

                            Label(productionPreview ? "PRODUCTION PREVIEW • SIMULATED" : "DEMO • SIMULATED CONNECTIONS",
                                  systemImage: "info.circle")
                                .font(.caption.bold())
                                .foregroundStyle(JRPalette.color(UserDefaults.standard.integer(forKey: "accent")))
                        }

                        Label("5 / 5 simulated devices connected", systemImage: "network")
                            .font(.subheadline.bold())
                            .foregroundStyle(JRPalette.color(UserDefaults.standard.integer(forKey: "accent")))
                        Text("Your devices")
                            .font(.title2.bold())

                        if devices.isEmpty {
                            ContentUnavailableView("No paired devices", systemImage: "laptopcomputer", description: Text("Real pairing is not available in this build."))
                        }
                        ForEach(devices) { device in
                            NavigationLink {
                                DeviceView(device: device, advanced: productionPreview)
                            } label: {
                                DeviceCard(device: device)
                            }
                            .buttonStyle(.plain)
                        }

                        if productionPreview {
                        Button {
                            showPairing = true
                        } label: {
                            Label("Add Device", systemImage: "plus.circle")
                                .frame(maxWidth: .infinity)
                                .padding()
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(JRPalette.color(UserDefaults.standard.integer(forKey: "accent")))
                        }
                    }
                    .padding()
                }
                .navigationTitle("Dashboard")
                .sheet(isPresented: $showPairing) {
                    PairingView()
                }
            }
            .tabItem {
                Label("Devices", systemImage: "laptopcomputer")
            }

            if productionPreview {
            NavigationStack {
                List {
                    Section("Connection") {
                        Label("Local Network", systemImage: "wifi")
                        Label("Internet", systemImage: "globe")
                        Label("Private VPN", systemImage: "lock.shield")
                    }

                    Section {
                        Text("Concept mode: no real network connections are established.")
                            .foregroundStyle(.secondary)
                    }
                }
                .navigationTitle("Connections")
            }
            .tabItem {
                Label("Connect", systemImage: "network")
            }

            }
            NavigationStack {
                Form {
                    Section("Appearance") {
                        VStack(alignment: .leading) {
                            Text("Glass intensity")
                            Slider(value: $glassIntensity, in: 0...1)
                            Text("Glass-style material preview")
                                .padding(12)
                                .frame(maxWidth: .infinity)
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
                                .overlay(RoundedRectangle(cornerRadius: 16).fill(accentColor.opacity(glassIntensity * 0.22)))
                        }
                        .listRowBackground(Color.clear)
                        Picker("Accent", selection: $accent) {
                            Label("Mint", systemImage: "circle.fill").tag(0)
                            Label("Blue", systemImage: "circle.fill").tag(1)
                            Label("Purple", systemImage: "circle.fill").tag(2)
                            Label("Red", systemImage: "circle.fill").tag(3)
                            Label("Orange", systemImage: "circle.fill").tag(4)
                            Label("Yellow", systemImage: "circle.fill").tag(5)
                            Label("Green", systemImage: "circle.fill").tag(6)
                            Label("Pink", systemImage: "circle.fill").tag(7)
                            Label("Cyan", systemImage: "circle.fill").tag(8)
                            Label("Indigo", systemImage: "circle.fill").tag(9)
                            Label("Teal", systemImage: "circle.fill").tag(10)
                            Label("Monochrome", systemImage: "circle.fill").tag(11)
                        }
                        Picker("Theme", selection: $appearance) {
                            Text("System").tag(0)
                            Text("Light").tag(1)
                            Text("Dark").tag(2)
                        }
                    }

                    if productionPreview {
                    Section("Security") {
                        Button {
                            let context = LAContext()
                            var error: NSError?
                            guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
                                securityMessage = "Device authentication is unavailable."
                                securityNotice = true
                                return
                            }
                            Task { @MainActor in
                                do {
                                    if try await context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: "Change JR Connect app lock") {
                                        faceLock.toggle()
                                    }
                                } catch {
                                    securityMessage = "Authentication was not completed."
                                    securityNotice = true
                                }
                            }
                        } label: {
                            Label(faceLock ? "Disable Face ID / device lock" : "Enable Face ID / device lock", systemImage: "faceid")
                        }
                    }
                    }
                    Section("About") {
                        LabeledContent("Application", value: "JR Connect")
                        LabeledContent("Version", value: "0.2.0")
                        LabeledContent("Build", value: Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "Unknown")
                        LabeledContent("Mode", value: productionPreview ? "Production preview (demo)" : "Demo")
                    }
                    Section {
                        Button {
                            logoTaps += 1
                            if logoTaps == 10 {
                                logoTaps = 0
                                productionPreview.toggle()
                                modeNotice = true
                            }
                        } label: {
                            JRLogo().frame(width: 86, height: 86)
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("JR Connect logo")
                        .listRowBackground(Color.clear)
                    }
                }
                .alert("Preview mode", isPresented: $modeNotice) {
                    Button("OK", role: .cancel) {}
                } message: {
                    Text(productionPreview ? "Simulated laptops and Chromebooks enabled. No real connection." : "Demo mode restored. Five simulated devices available.")
                }
                .alert("Security", isPresented: $securityNotice) {
                    Button("OK", role: .cancel) {}
                } message: { Text(securityMessage) }
                .navigationTitle("Settings")
            }
            .tabItem {
                Label("Settings", systemImage: "gearshape")
            }
        }
        .tint(accentColor)
        .preferredColorScheme(
            appearance == 1 ? .light :
            appearance == 2 ? .dark : nil
        )
    }
}

struct DeviceCard: View {
    let device: JRDevice

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: device.icon)
                    .font(.system(size: 36))
                    .foregroundStyle(JRPalette.color(UserDefaults.standard.integer(forKey: "accent")))

                VStack(alignment: .leading) {
                    Text(device.name)
                        .font(.headline)

                    Text(device.model)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Text("SIM • ONLINE")
                    .font(.caption2.bold())
                    .foregroundStyle(.secondary)

                Image(systemName: "chevron.right")
                    .foregroundStyle(.secondary)
            }

            HStack {
                Label("\(device.cpu)%", systemImage: "cpu")
                Spacer()
                Label("\(device.ram)%", systemImage: "memorychip")
                Spacer()
                Label("\(device.battery)%", systemImage: "battery.75percent")
            }
            .font(.caption)
        }
        .padding(20)
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }
}

struct DeviceView: View {
    let device: JRDevice
    let advanced: Bool
    @State private var ramHistory: [Int] = []
    @State private var temperature = 42
    @State private var latency = 18
    @State private var updated = Date()
    @State private var samples = 0
    @State private var battery = 0
    private var storageUsed: Double { device.storageGiB * 0.52 }

    @State private var history: [Int] = [12, 18, 9, 22, 14, 12]
    @State private var cpu = 12
    @State private var ram = 38
    @State private var androidRunning = false
    @State private var terminalInput = ""
    @State private var terminalOutput = "JR OS Lite — simulated terminal\n"
    @State private var powerAlert = false
    @State private var powerAction = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Label("Simulated device", systemImage: "info.circle")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Text("System Monitor")
                    .font(.title2.bold())

                Chart(history.indices, id: \.self) { index in
                    LineMark(x: .value("Sample", index), y: .value("CPU %", history[index]))
                        .foregroundStyle(JRPalette.color(UserDefaults.standard.integer(forKey: "accent")))
                        .interpolationMethod(.monotone)
                }
                .chartYScale(domain: 0...100)
                .frame(height: 130)
                .accessibilityLabel("Simulated CPU history")

                MetricView(title: "CPU", value: cpu, icon: "cpu")
                MetricView(title: "Memory", value: ram, icon: "memorychip")
                MetricView(title: "Battery", value: battery, icon: "battery.75percent")
                MetricView(title: "Storage", value: 52, icon: "internaldrive")

                Chart(ramHistory.indices, id: \.self) { index in
                    LineMark(x: .value("Sample", index), y: .value("RAM %", ramHistory[index]))
                        .foregroundStyle(.blue)
                }
                .chartYScale(domain: 0...100)
                .frame(height: 100)
                .accessibilityLabel("Simulated memory history")
                VStack(alignment: .leading, spacing: 12) {
                    LabeledContent("CPU logical cores (assumed)", value: "\(device.cores)")
                    LabeledContent("Memory used / total", value: String(format: "%.2f / %.0f GiB", device.memoryGiB * Double(ram) / 100, device.memoryGiB))
                    LabeledContent("Storage used / total", value: String(format: "%.1f / %.0f GiB", storageUsed, device.storageGiB))
                    LabeledContent("CPU temperature", value: "\(temperature) °C")
                    LabeledContent("Simulated latency", value: "\(latency) ms")
                    LabeledContent("Last sample", value: updated.formatted(date: .omitted, time: .standard))
                    Text("Synthetic telemetry • assumed hardware capacities • updates every 3 seconds")
                        .font(.caption).foregroundStyle(.secondary)
                }
                .padding()
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
                Button("Refresh simulated statistics") { sample() }
                .buttonStyle(.bordered)

                if advanced {
                Text("Remote Desktop")
                    .font(.title2.bold())

                NavigationLink {
                    RemoteDesktopView()
                } label: {
                    VStack(spacing: 12) {
                        Image(systemName: "desktopcomputer")
                            .font(.system(size: 60))
                            .foregroundStyle(JRPalette.color(UserDefaults.standard.integer(forKey: "accent")))

                        Text("Open Remote Desktop")
                            .font(.headline)

                        Text("Interactive preview")
                            .font(.caption)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(30)
                    .background(.thinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 24))
                }
                .buttonStyle(.plain)

                Text("Android Runtime")
                    .font(.title2.bold())

                Toggle("Simulated Android", isOn: $androidRunning)
                    .padding()
                    .background(.thinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                Text(androidRunning ? "Android running (demo)" : "Android stopped (demo)")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Text("Terminal")
                    .font(.title2.bold())

                VStack(alignment: .leading) {
                    ScrollView {
                        Text(terminalOutput)
                            .font(.system(.caption, design: .monospaced))
                            .foregroundStyle(.green)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .frame(height: 140)

                    HStack {
                        TextField("Enter demo command", text: $terminalInput)
                            .foregroundStyle(.white)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)

                        Button("Run") {
                            runDemoCommand()
                        }
                        .foregroundStyle(JRPalette.color(UserDefaults.standard.integer(forKey: "accent")))
                    }
                }
                .padding()
                .background(Color.black)
                .clipShape(RoundedRectangle(cornerRadius: 16))

                Text("File Manager")
                    .font(.title2.bold())

                ForEach(["Documents", "Downloads", "Pictures", "Desktop"], id: \.self) { folder in
                    NavigationLink {
                        List {
                            Section("Simulated contents") {
                                Text(folder == "Documents" ? "Welcome.txt" : "No demo files")
                            }
                        }
                        .navigationTitle(folder)
                    } label: {
                        Label(folder, systemImage: "folder.fill")
                            .foregroundStyle(JRPalette.color(UserDefaults.standard.integer(forKey: "accent")))
                    }
                    .padding(8)
                }

                Text("Power Controls")
                    .font(.title2.bold())

                HStack {
                    Button {
                        powerAction = "Restart"
                        powerAlert = true
                    } label: {
                        Label("Restart", systemImage: "arrow.clockwise")
                    }

                    Spacer()

                    Button(role: .destructive) {
                        powerAction = "Shutdown"
                        powerAlert = true
                    } label: {
                        Label("Shutdown", systemImage: "power")
                    }
                }
                .buttonStyle(.bordered)
                }
            }
            .padding()
        }
        .navigationTitle(device.name)
        .onAppear {
            cpu = device.cpu
            ram = device.ram
            battery = device.battery
            history = [cpu]
            ramHistory = [ram]
        }
        .task {
            while !Task.isCancelled {
                do { try await Task.sleep(for: .seconds(3)) } catch { break }
                if !Task.isCancelled { sample() }
            }
        }
        .alert("Simulate \(powerAction)?", isPresented: $powerAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Simulate") {
                terminalOutput += "\n\(powerAction) simulated.\n"
            }
        } message: {
            Text("No real device will be affected.")
        }
    }

    private func sample() {
        withAnimation {
            cpu = min(95, max(2, cpu + Int.random(in: -8...8)))
            ram = min(90, max(20, ram + Int.random(in: -2...2)))
            temperature = 35 + cpu / 3
            latency = max(5, latency + Int.random(in: -3...3))
            latency = min(80, latency)
            samples += 1
            if samples % 100 == 0 { battery = max(0, battery - 1) }
            history.append(cpu)
            ramHistory.append(ram)
            if history.count > 20 { history.removeFirst() }
            if ramHistory.count > 20 { ramHistory.removeFirst() }
            updated = Date()
        }
    }

    func runDemoCommand() {
        let command = terminalInput.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !command.isEmpty else { return }

        terminalOutput += "\n$ \(command)\n"

        switch command {
        case "help":
            terminalOutput += "Demo commands: help, uname, ls, clear\n"
        case "uname":
            terminalOutput += "JR OS Lite — Linux (simulated)\n"
        case "ls":
            terminalOutput += "Desktop Documents Downloads Pictures\n"
        case "clear":
            terminalOutput = ""
        default:
            terminalOutput += "Command not available in concept mode.\n"
        }

        terminalInput = ""
    }
}

struct MetricView: View {
    let title: String
    let value: Int
    let icon: String

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Label(title, systemImage: icon)
                Spacer()
                Text("\(value)%")
                    .font(.headline.monospacedDigit())
            }

            ProgressView(value: Double(value), total: 100)
                .tint(JRPalette.color(UserDefaults.standard.integer(forKey: "accent")))
        }
        .padding()
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

struct RemoteDesktopView: View {
    @State private var cursor = CGSize.zero
    @State private var keyboardInput = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                ZStack {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(
                            LinearGradient(
                                colors: [.black, .teal],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )

                    VStack {
                        Text("JR OS")
                            .font(.largeTitle.bold())
                        Text("Desktop Preview")
                            .font(.caption)
                    }
                    .foregroundStyle(.white)

                    Image(systemName: "cursorarrow")
                        .foregroundStyle(.white)
                        .offset(cursor)
                }
                .frame(height: 230)
                .clipped()

                Text("Virtual Trackpad")
                    .font(.headline)

                RoundedRectangle(cornerRadius: 20)
                    .fill(.thinMaterial)
                    .frame(height: 200)
                    .overlay {
                        Label("Drag to move cursor", systemImage: "hand.draw")
                            .foregroundStyle(.secondary)
                    }
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                cursor = CGSize(
                                    width: min(120, max(-120, value.translation.width)),
                                    height: min(90, max(-90, value.translation.height))
                                )
                            }
                    )

                TextField("Virtual keyboard", text: $keyboardInput)
                    .textFieldStyle(.roundedBorder)

                Text("Simulation only — not connected to a real computer.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding()
        }
        .navigationTitle("Remote Desktop")
    }
}

struct PairingView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var address = ""
    @State private var showNotice = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Image(systemName: "qrcode.viewfinder")
                    .font(.system(size: 90))
                    .foregroundStyle(JRPalette.color(UserDefaults.standard.integer(forKey: "accent")))

                Text("Pair a Device")
                    .font(.largeTitle.bold())

                Text("Enter your JR OS device address.")
                    .foregroundStyle(.secondary)

                TextField("Device address", text: $address)
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)

                Button("Pair Device") {
                    showNotice = true
                }
                .buttonStyle(.borderedProminent)
                .tint(JRPalette.color(UserDefaults.standard.integer(forKey: "accent")))
                .disabled(address.isEmpty)

                Text("Pairing is simulated in Concept 002.")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer()
            }
            .padding()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
            .alert("Concept Mode", isPresented: $showNotice) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Real device pairing will be available in a future build.")
            }
        }
    }
}

struct JRLogo: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18)
                .fill(LinearGradient(colors: [.black, .teal.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing))
            VStack(spacing: 2) {
                Image(systemName: "wifi").font(.caption)
                Text("JR").font(.system(size: 28, weight: .black, design: .rounded))
                Text("CONNECT").font(.system(size: 7, weight: .bold))
            }.foregroundStyle(JRPalette.color(UserDefaults.standard.integer(forKey: "accent")))
        }
        .overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(.mint.opacity(0.7)))
    }
}

struct JRLockView: View {
    @AppStorage("faceLock") private var enabled = false
    @AppStorage("productionPreview") private var productionPreview = false
    @Environment(\.scenePhase) private var phase
    @State private var unlocked = false
    @State private var busy = false
    @State private var errorText = ""
    @State private var generation = 0
    var body: some View {
        Group {
            if !productionPreview || !enabled || unlocked {
                ContentView()
            } else {
                VStack(spacing: 20) {
                    JRLogo().frame(width: 100, height: 100)
                    Text("JR Connect locked").font(.title.bold())
                    Button("Unlock", systemImage: "faceid") { authenticate() }
                        .buttonStyle(.borderedProminent)
                        .disabled(busy)
                    Text(errorText).font(.caption)
                }.padding()
            }
        }
        .onChange(of: phase) { _, next in
            if next == .background {
                generation += 1
                unlocked = false
            }
        }
        .onChange(of: productionPreview) { _, next in
            generation += 1
            unlocked = false
            if next && enabled { authenticate() }
        }
        .onChange(of: enabled) { _, next in
            unlocked = false
            if next && productionPreview { authenticate() }
        }
    }
    private func authenticate() {
        guard !busy else { return }
        busy = true
        let attempt = generation
        let context = LAContext()
        Task { @MainActor in
            defer { busy = false }
            do {
                let ok = try await context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: "Unlock JR Connect")
                if attempt == generation && phase != .background { unlocked = ok }
            } catch { errorText = "Authentication unsuccessful. Try again." }
        }
    }
}

struct JRPalette {
    static func color(_ index: Int) -> Color {
        let colors: [Color] = [.mint, .blue, .purple, .red, .orange, .yellow, .green, .pink, .cyan, .indigo, .teal, .primary]
        return colors[min(colors.count - 1, max(0, index))]
    }
}
