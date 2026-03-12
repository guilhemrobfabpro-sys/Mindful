import SwiftUI

struct ParentDashboardView: View {
    @StateObject private var viewModel = ParentDashboardViewModel()
    @State private var showInviteCode = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: MindfulSpacing.lg) {
                    // Invite Code Banner
                    if let code = viewModel.inviteCode {
                        InviteCodeCard(code: code)
                    } else {
                        MindfulButton(title: "Create Family") {
                            Task { await viewModel.createFamily() }
                        }
                    }

                    // Children List
                    if viewModel.children.isEmpty {
                        EmptyFamilyView()
                    } else {
                        ForEach(viewModel.children) { child in
                            ChildSummaryCard(child: child)
                        }
                    }

                    // Conversation Scripts (Premium)
                    ConversationScriptsCard()

                    Spacer(minLength: MindfulSpacing.xxl)
                }
                .padding(.horizontal, MindfulSpacing.lg)
                .padding(.top, MindfulSpacing.md)
            }
            .background(Color.MindfulTheme.background)
            .navigationTitle(L10n.Family.parentDashboard)
            .task {
                await viewModel.loadData()
            }
        }
    }
}

// MARK: - Invite Code Card

struct InviteCodeCard: View {
    let code: String
    @State private var copied = false

    var body: some View {
        MindfulCard {
            VStack(spacing: MindfulSpacing.md) {
                Text(L10n.Family.inviteCode)
                    .font(MindfulFont.label())
                    .foregroundStyle(Color.MindfulTheme.secondaryText)

                Text(code)
                    .font(.system(size: 36, weight: .bold, design: .monospaced))
                    .foregroundStyle(Color.MindfulTheme.primary)
                    .kerning(8)

                Button {
                    UIPasteboard.general.string = code
                    copied = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        copied = false
                    }
                } label: {
                    Label(
                        copied ? "Copied!" : "Copy code",
                        systemImage: copied ? "checkmark" : "doc.on.doc"
                    )
                    .font(MindfulFont.label())
                    .foregroundStyle(Color.MindfulTheme.primary)
                }

                Text("Share this code with your child to link their device.")
                    .font(MindfulFont.caption())
                    .foregroundStyle(Color.MindfulTheme.tertiaryText)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
        }
    }
}

// MARK: - Child Summary Card

struct ChildSummaryCard: View {
    let child: ChildSummary

    var body: some View {
        MindfulCard {
            VStack(alignment: .leading, spacing: MindfulSpacing.md) {
                HStack {
                    Image(systemName: "person.circle.fill")
                        .font(.title2)
                        .foregroundStyle(Color.MindfulTheme.primary)
                    Text(child.name)
                        .font(MindfulFont.bodyMedium())
                        .foregroundStyle(Color.MindfulTheme.darkText)
                    Spacer()
                    StreakBadge(count: child.streak)
                }

                // Today's summary
                HStack(spacing: MindfulSpacing.lg) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Friction events")
                            .font(MindfulFont.caption())
                            .foregroundStyle(Color.MindfulTheme.tertiaryText)
                        Text("\(child.frictionCompleted)/\(child.frictionTotal)")
                            .font(MindfulFont.bodyMedium())
                            .foregroundStyle(Color.MindfulTheme.darkText)
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Bypasses")
                            .font(MindfulFont.caption())
                            .foregroundStyle(Color.MindfulTheme.tertiaryText)
                        Text("\(child.frictionTotal - child.frictionCompleted)")
                            .font(MindfulFont.bodyMedium())
                            .foregroundStyle(
                                child.frictionTotal - child.frictionCompleted > 3
                                    ? Color.MindfulTheme.error
                                    : Color.MindfulTheme.darkText
                            )
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Reclaimed")
                            .font(MindfulFont.caption())
                            .foregroundStyle(Color.MindfulTheme.tertiaryText)
                        Text("\(child.minutesReclaimed) min")
                            .font(MindfulFont.bodyMedium())
                            .foregroundStyle(Color.MindfulTheme.success)
                    }
                }

                // Privacy note
                Text("Categories only — no app names or content visible.")
                    .font(MindfulFont.caption(11))
                    .foregroundStyle(Color.MindfulTheme.tertiaryText)
                    .italic()
            }
        }
    }
}

// MARK: - Empty State

struct EmptyFamilyView: View {
    var body: some View {
        VStack(spacing: MindfulSpacing.md) {
            Image(systemName: "person.2.fill")
                .font(.system(size: 48))
                .foregroundStyle(Color.MindfulTheme.tertiaryText)

            Text("No children connected yet")
                .font(MindfulFont.bodyMedium())
                .foregroundStyle(Color.MindfulTheme.secondaryText)

            Text("Share the invite code above with your child to get started.")
                .font(MindfulFont.caption())
                .foregroundStyle(Color.MindfulTheme.tertiaryText)
                .multilineTextAlignment(.center)
        }
        .padding(MindfulSpacing.xl)
    }
}

// MARK: - Conversation Scripts

struct ConversationScriptsCard: View {
    var body: some View {
        MindfulCard {
            VStack(alignment: .leading, spacing: MindfulSpacing.md) {
                Label {
                    Text("Conversation Starters")
                        .font(MindfulFont.bodyMedium())
                } icon: {
                    Image(systemName: "bubble.left.and.bubble.right.fill")
                        .foregroundStyle(Color.MindfulTheme.primary)
                }

                Text("Weekly suggestions to help you talk about screen time with your child — written by our psychologist.")
                    .font(MindfulFont.caption())
                    .foregroundStyle(Color.MindfulTheme.secondaryText)

                VStack(alignment: .leading, spacing: MindfulSpacing.sm) {
                    ScriptItem(text: "\"I noticed you're doing great with your mindful pauses. What's been helping?\"")
                    ScriptItem(text: "\"Is there anything about the app that frustrates you? Let's adjust it together.\"")
                }
            }
        }
    }
}

struct ScriptItem: View {
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: MindfulSpacing.sm) {
            Image(systemName: "quote.opening")
                .font(.caption2)
                .foregroundStyle(Color.MindfulTheme.primary)
            Text(text)
                .font(MindfulFont.caption())
                .foregroundStyle(Color.MindfulTheme.darkText)
                .italic()
        }
    }
}

// MARK: - View Model

struct ChildSummary: Identifiable {
    let id: UUID
    var name: String
    var streak: Int
    var frictionCompleted: Int
    var frictionTotal: Int
    var minutesReclaimed: Int
}

@MainActor
final class ParentDashboardViewModel: ObservableObject {
    @Published var inviteCode: String?
    @Published var children: [ChildSummary] = []
    @Published var familyId: UUID?

    func loadData() async {
        guard let userId = AuthService.shared.currentUserId else { return }

        // Load family data from Supabase
        // This is a simplified version — in production, use a dedicated endpoint
        do {
            let families: [Family] = try await SupabaseService.shared.client
                .from("families")
                .select()
                .eq("parent_user_id", value: userId.uuidString)
                .execute()
                .value

            if let family = families.first {
                inviteCode = family.inviteCode
                familyId = family.id

                let members = try await SupabaseService.shared.getFamilyMembers(familyId: family.id)
                // Load summary for each child
                children = members.map { member in
                    ChildSummary(
                        id: member.childUserId,
                        name: member.childName ?? "Child",
                        streak: 0,
                        frictionCompleted: 0,
                        frictionTotal: 0,
                        minutesReclaimed: 0
                    )
                }
            }
        } catch {
            print("Error loading family data: \(error)")
        }
    }

    func createFamily() async {
        guard let userId = AuthService.shared.currentUserId else { return }

        do {
            let family = try await SupabaseService.shared.createFamily(parentUserId: userId)
            inviteCode = family.inviteCode
            familyId = family.id
        } catch {
            print("Error creating family: \(error)")
        }
    }
}
