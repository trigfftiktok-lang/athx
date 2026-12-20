import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var licenseManager: LicenseManager
    @State private var selectedGame: FreeFireSection?
    @State private var downloadingAssetID: Int?

    private let games: [FreeFireSection] = [
        FreeFireSection(title: "FREE FIRE", subtitle: "STANDARD EDITION", imageName: "FreeFireLogo", mode: "FF_NORMAL"),
        FreeFireSection(title: "FREE FIRE MAX", subtitle: "MAX EDITION", imageName: "FreeFireMaxLogo", mode: "FF_MAX"),
        FreeFireSection(title: "FREE FIRE INDIA", subtitle: "INDIA EDITION", imageName: "FreeFireIndiaLogo", mode: "FF_INDIA")
    ]

    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Spacer(minLength: 42)

                    Image("ATHExternalLogo")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 78, height: 78)
                        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .stroke(Color(red: 0.48, green: 0.82, blue: 0.62).opacity(0.72), lineWidth: 1)
                        }
                        .shadow(color: Color.black.opacity(0.10), radius: 18, y: 8)

                    Text("ATH EXTERNAL")
                        .font(.system(size: 29, weight: .black, design: .monospaced))
                        .tracking(2.2)
                        .foregroundStyle(Color.black)
                        .padding(.top, 14)

                    Text("SELECT YOUR GAME")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .tracking(2.0)
                        .foregroundStyle(Color.black.opacity(0.52))
                        .padding(.top, 8)

                    VStack(spacing: 14) {
                        ForEach(games) { game in
                            VStack(spacing: 9) {
                                Button { selectedGame = game } label: {
                                    HStack(spacing: 16) {
                                        Image(game.imageName).resizable().scaledToFill().frame(width: 48, height: 48).clipShape(Circle()).overlay { Circle().stroke(Color(red: 0.48, green: 0.82, blue: 0.62).opacity(0.55), lineWidth: 1) }
                                        VStack(alignment: .leading, spacing: 5) {
                                            Text(game.title).font(.system(size: 17, weight: .bold, design: .rounded)).tracking(0.6).foregroundStyle(Color.black)
                                            Text(game.subtitle).font(.system(size: 10, weight: .semibold, design: .monospaced)).tracking(1.1).foregroundStyle(Color.black.opacity(0.48))
                                        }
                                        Spacer()
                                        Image(systemName: "chevron.right").font(.system(size: 14, weight: .bold)).foregroundStyle(Color.black.opacity(0.55))
                                    }
                                    .padding(.horizontal, 18).frame(height: 78).background(Color.white, in: RoundedRectangle(cornerRadius: 20, style: .continuous)).overlay { RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color(red: 0.48, green: 0.82, blue: 0.62).opacity(0.72), lineWidth: 1.2) }.shadow(color: Color.black.opacity(0.08), radius: 15, y: 7)
                                }.buttonStyle(.plain)

                                ForEach(licenseManager.externalAssets[game.mode] ?? []) { asset in
                                    Button {
                                        downloadingAssetID = asset.id
                                        Task { await licenseManager.downloadExternalAsset(asset); downloadingAssetID = nil }
                                    } label: {
                                        HStack(spacing: 10) {
                                            Image(systemName: downloadingAssetID == asset.id ? "arrow.down.circle" : licenseManager.downloadedExternalAssetIDs.contains(asset.id) ? "checkmark.circle.fill" : "arrow.down.circle")
                                                .foregroundStyle(Color(red: 0.20, green: 0.56, blue: 0.34))
                                            VStack(alignment: .leading, spacing: 3) {
                                                Text(asset.buttonName).font(.system(size: 14, weight: .semibold, design: .rounded)).foregroundStyle(Color.black)
                                                Text(".3106 · \(ByteCountFormatter.string(fromByteCount: Int64(asset.sizeBytes), countStyle: .file))").font(.system(size: 9, weight: .medium, design: .monospaced)).foregroundStyle(Color.black.opacity(0.45))
                                            }
                                            Spacer()
                                            if downloadingAssetID == asset.id { ProgressView().tint(Color.black) } else { Text(licenseManager.downloadedExternalAssetIDs.contains(asset.id) ? "READY" : "GET").font(.system(size: 9, weight: .bold, design: .monospaced)).foregroundStyle(Color.black.opacity(0.55)) }
                                        }.padding(.horizontal, 16).frame(minHeight: 52).background(Color.white, in: RoundedRectangle(cornerRadius: 15, style: .continuous)).overlay { RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(Color(red: 0.48, green: 0.82, blue: 0.62).opacity(0.48), lineWidth: 1) }
                                    }.buttonStyle(.plain)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 34)

                    Text("ATH EXTERNAL / GAME SELECT")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .tracking(1.4)
                        .foregroundStyle(Color.black.opacity(0.38))
                        .padding(.top, 28)

                    Spacer(minLength: 38)
                }
                .frame(maxWidth: .infinity)
            }

            if licenseManager.maintenanceEnabled {
                ATHExternalMaintenanceOverlay(message: licenseManager.maintenanceMessage)
                    .transition(.opacity)
                    .zIndex(10)
            }
        }
        .preferredColorScheme(.light)
        .alert(item: $selectedGame) { game in
            Alert(
                title: Text(game.title),
                message: Text("Selected game section"),
                dismissButton: .default(Text("OK"))
            )
        }
    }
}

private struct ATHExternalMaintenanceOverlay: View {
    let message: String

    var body: some View {
        ZStack {
            Color.white.opacity(0.985)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Image("ATHExternalLogo")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 82, height: 82)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(Color(red: 0.48, green: 0.82, blue: 0.62).opacity(0.72), lineWidth: 1)
                    }
                    .shadow(color: Color.black.opacity(0.10), radius: 18, y: 8)

                Text("ATH EXTERNAL")
                    .font(.system(size: 27, weight: .black, design: .monospaced))
                    .tracking(2.0)
                    .foregroundStyle(Color.black)
                    .padding(.top, 15)

                Text("MAINTENANCE MODE")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .tracking(2.0)
                    .foregroundStyle(Color(red: 0.28, green: 0.56, blue: 0.38))
                    .padding(.top, 9)

                VStack(spacing: 12) {
                    Image(systemName: "wrench.and.screwdriver.fill")
                        .font(.system(size: 30, weight: .semibold))
                        .foregroundStyle(Color.black)
                    Text(message)
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Color.black.opacity(0.70))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 26)
                .frame(maxWidth: 390, minHeight: 160)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(Color(red: 0.48, green: 0.82, blue: 0.62).opacity(0.72), lineWidth: 1.2)
                }
                .shadow(color: Color.black.opacity(0.08), radius: 18, y: 8)
                .padding(.top, 30)

                Text("LIVE STATUS / WAIT FOR ONLINE SIGNAL")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .tracking(1.1)
                    .foregroundStyle(Color.black.opacity(0.40))
                    .padding(.top, 24)
            }
            .padding(.horizontal, 24)
        }
        .allowsHitTesting(true)
    }
}

private struct FreeFireSection: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let imageName: String
    let mode: String
}
