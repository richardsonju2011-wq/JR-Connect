
import SwiftUI
import Charts

@main
struct JRConnectApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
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
}

struct ContentView: View {
    @AppStorage("appearance") private var appearance = 0
    @State private var showPairing = false
    @AppStorage("accent") private var accent = 0
    private var accentColor: Color { [Color.mint, .blue, .purple][min(2, max(0, accent))] }

    let devices = [
        JRDevice(
            name: "JR Chromebook",
            model: "Obiwan • ARM64",
            icon: "laptopcomputer",
            battery: 87,
            cpu: 12,
            ram: 38,
            online: true
        ),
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

    var body: some View {
        TabView {
            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        VStack(alignment: .leading, spacing: 8) {
                            Image(systemName: "point.3.connected.trianglepath.dotted")
                                .font(.system(size: 40))
                                .foregroundStyle(.mint)

                            Text("JR Connect")
                                .font(.largeTitle.bold())

                            Text("Your devices. Anywhere.")
                                .foregroundStyle(.secondary)

                            Label("CONCEPT 002 • DEMO",
                                  systemImage: "info.circle")
                                .font(.caption.bold())
                                .foregroundStyle(.mint)
                        }

                        Text("Your devices")
                            .font(.title2.bold())

                        ForEach(devices) { device in
                            NavigationLink {
                                DeviceView(device: device)
                            } label: {
                                DeviceCard(device: device)
                            }
                            .buttonStyle(.plain)
                        }

                        Button {
                            showPairing = true
                        } label: {
                            Label("Add Device", systemImage: "plus.circle")
                                .frame(maxWidth: .infinity)
                                .padding()
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.mint)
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

            NavigationStack {
                Form {
                    Section("Appearance") {
                        Picker("Accent", selection: $accent) {
                            Text("Mint").tag(0)
                            Text("Blue").tag(1)
                            Text("Purple").tag(2)
                        }
                        Picker("Theme", selection: $appearance) {
                            Text("System").tag(0)
                            Text("Light").tag(1)
                            Text("Dark").tag(2)
                        }
                    }

                    Section("About") {
                        LabeledContent("Application", value: "JR Connect")
                        LabeledContent("Version", value: "0.2.0")
                        LabeledContent("Build", value: "Concept 002")
                        LabeledContent("Mode", value: "Simulation")
                    }
                }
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
                    .foregroundStyle(.mint)

                VStack(alignment: .leading) {
                    Text(device.name)
                        .font(.headline)

                    Text(device.model)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Text("DEMO")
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

                Chart(Array(history.enumerated()), id: \.offset) { sample in
                    LineMark(x: .value("Sample", sample.offset), y: .value("CPU %", sample.element))
                        .foregroundStyle(.mint)
                        .interpolationMethod(.monotone)
                }
                .chartYScale(domain: 0...100)
                .frame(height: 130)
                .accessibilityLabel("Simulated CPU history")

                MetricView(title: "CPU", value: cpu, icon: "cpu")
                MetricView(title: "Memory", value: ram, icon: "memorychip")
                MetricView(title: "Battery", value: device.battery, icon: "battery.75percent")
                MetricView(title: "Storage", value: 52, icon: "internaldrive")

                Button("Refresh demo statistics") {
                    withAnimation {
                        cpu = Int.random(in: 5...45)
                        ram = Int.random(in: 30...65)
                        history.append(cpu)
                        if history.count > 20 { history.removeFirst() }
                    }
                }
                .buttonStyle(.bordered)

                Text("Remote Desktop")
                    .font(.title2.bold())

                NavigationLink {
                    RemoteDesktopView()
                } label: {
                    VStack(spacing: 12) {
                        Image(systemName: "desktopcomputer")
                            .font(.system(size: 60))
                            .foregroundStyle(.mint)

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
                        .foregroundStyle(.mint)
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
                            .foregroundStyle(.mint)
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
            .padding()
        }
        .navigationTitle(device.name)
        .onAppear {
            cpu = device.cpu
            ram = device.ram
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
                .tint(.mint)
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
                    .foregroundStyle(.mint)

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
                .tint(.mint)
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
