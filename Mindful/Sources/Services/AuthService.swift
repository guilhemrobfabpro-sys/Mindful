import Foundation
import SwiftUI
import AuthenticationServices
import Supabase

@MainActor
final class AuthService: ObservableObject {
    static let shared = AuthService()

    @Published var isAuthenticated = false
    @Published var currentUserId: UUID?
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let supabase = SupabaseService.shared

    private init() {}

    // MARK: - Session Restore

    func restoreSession() async {
        do {
            let session = try await supabase.client.auth.session
            currentUserId = session.user.id
            isAuthenticated = true
        } catch {
            isAuthenticated = false
            currentUserId = nil
        }
    }

    // MARK: - Email/Password Auth

    func signUpWithEmail(email: String, password: String) async throws {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let response = try await supabase.client.auth.signUp(
                email: email,
                password: password
            )
            currentUserId = response.user.id
            isAuthenticated = true
        } catch {
            errorMessage = error.localizedDescription
            throw error
        }
    }

    func signInWithEmail(email: String, password: String) async throws {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let session = try await supabase.client.auth.signIn(
                email: email,
                password: password
            )
            currentUserId = session.user.id
            isAuthenticated = true
        } catch {
            errorMessage = error.localizedDescription
            throw error
        }
    }

    // MARK: - Apple Sign In

    func signInWithApple(credential: ASAuthorizationAppleIDCredential) async throws {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        guard let identityToken = credential.identityToken,
              let tokenString = String(data: identityToken, encoding: .utf8) else {
            errorMessage = "Failed to get Apple ID token"
            return
        }

        do {
            let session = try await supabase.client.auth.signInWithIdToken(
                credentials: .init(
                    provider: .apple,
                    idToken: tokenString
                )
            )
            currentUserId = session.user.id
            isAuthenticated = true
        } catch {
            errorMessage = error.localizedDescription
            throw error
        }
    }

    // MARK: - Google Sign In

    func signInWithGoogle() async throws {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        // Google Sign In requires the GoogleSignIn SDK.
        // For MVP, we use Supabase's OAuth flow which opens a web browser.
        do {
            try await supabase.client.auth.signInWithOAuth(
                provider: .google,
                redirectTo: URL(string: "com.mindful.app://auth-callback")
            )
        } catch {
            errorMessage = error.localizedDescription
            throw error
        }
    }

    // MARK: - Sign Out

    func signOut() async {
        do {
            try await supabase.client.auth.signOut()
        } catch {
            // Sign out locally even if server call fails
        }
        isAuthenticated = false
        currentUserId = nil
    }

    // MARK: - Account Deletion

    func deleteAccount() async throws {
        guard let userId = currentUserId else { return }

        // Call Supabase Edge Function to handle cascade deletion
        let response = try await supabase.client.functions.invoke(
            "delete-user",
            options: .init(body: ["user_id": userId.uuidString])
        )

        // Sign out after deletion
        await signOut()
    }
}
