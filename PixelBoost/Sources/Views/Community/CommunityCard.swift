import SwiftUI

/// "Our Discord server" card: icon, name, description, members online and
/// in total, and a Join button with the invite. Data and wording come from
/// the Rust core (`communityInfo` / `communityRefresh`, which blocks on the
/// network, so it runs off the main actor).
struct CommunityCard: View {
    @State private var info: CommunityInfo = communityInfo()
    @Environment(\.openURL) private var openURL

    private let blurple = Color(red: 88 / 255, green: 101 / 255, blue: 242 / 255)

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 14) {
                AsyncImage(url: info.iconUrl.flatMap(URL.init(string:))) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    Text(info.initials).font(.title3.bold()).foregroundStyle(.white)
                }
                .frame(width: 56, height: 56)
                .background(blurple)
                .clipShape(RoundedRectangle(cornerRadius: 17, style: .continuous))
                .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text("OUR DISCORD SERVER").font(.caption2.weight(.bold)).tracking(1.4).foregroundStyle(blurple)
                    Text(info.name).font(.headline).foregroundStyle(.primary).lineLimit(2)
                    if !info.description.isEmpty {
                        Text(info.description).font(.subheadline).foregroundStyle(Theme.dim).lineLimit(3)
                    }
                }
            }
            if !info.onlineLabel.isEmpty || !info.membersLabel.isEmpty {
                HStack(spacing: 16) {
                    if !info.onlineLabel.isEmpty { stat(info.onlineLabel, dot: .green) }
                    if !info.membersLabel.isEmpty { stat(info.membersLabel, dot: Theme.dim) }
                }
            }
            Button {
                if let url = URL(string: info.inviteUrl) { openURL(url) }
            } label: {
                Label("Join the server", systemImage: "person.2.wave.2.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 11)
                    .background(blurple, in: Capsule())
                    .foregroundStyle(.white)
            }
            .buttonStyle(.plain)
        }
        .padding(16)
        .background(LinearGradient(colors: [blurple.opacity(0.28), Theme.card2], startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(blurple.opacity(0.35)))
        .task { info = await Task.detached(priority: .utility) { communityRefresh() }.value }
    }

    private func stat(_ text: String, dot: Color) -> some View {
        HStack(spacing: 6) {
            Circle().fill(dot).frame(width: 8, height: 8)
            Text(text).font(.subheadline.weight(.semibold).monospacedDigit())
        }
    }
}
