import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct LoginView: View {
    @AppStorage("kidName") private var kidName = ""
    @State private var name = ""
    @State private var isSigningIn = false
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @FocusState private var nameFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 14) {
                Spacer()
                Image("dino_logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 136)
                Text("Creative\nStory Spark")
                    .font(.system(size: 42, weight: .bold, design: .rounded))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white)
                Spacer()
            }
            .frame(maxWidth: .infinity)
            .background(SpaceBackground(seed: 5))

            VStack(alignment: .leading, spacing: 14) {
                Text("What’s your name?")
                    .font(.system(.subheadline, design: .rounded, weight: .heavy))
                    .foregroundStyle(Color.ink)
                TextField("", text: $name)
                    .font(.system(.title3, design: .rounded, weight: .bold))
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled()
                    .focused($nameFocused)
                    .padding(.horizontal, 16)
                    .frame(minHeight: 54)
                    .background(RoundedRectangle(cornerRadius: 16).stroke(nameFocused ? Color.ink : Color.line, lineWidth: 2))
                SparkButton(title: "Enter my universe") {
                    Task { await signIn() }
                }
                .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty || isSigningIn)
                .opacity(name.trimmingCharacters(in: .whitespaces).isEmpty ? 0.4 : 1)
            }
            .padding(.horizontal, 22)
            .padding(.top, 24)
            .padding(.bottom, 12)
            .background(Color.white)
        }
        .background(Color.white.ignoresSafeArea(edges: .bottom))
        .alert(alertMessage, isPresented: $showingAlert) {
            Button("OK", role: .cancel) {}
        }
        .onAppear { name = kidName }
    }

    func signIn() async {
        isSigningIn = true
        let cleanName = name.trimmingCharacters(in: .whitespaces)
        do {
            let result = try await Auth.auth().signInAnonymously()
            let uid = result.user.uid
            try await Firestore.firestore().collection("users").document(uid).setData(["name": cleanName], merge: true)
            kidName = cleanName
        } catch {
            alertMessage = "Oops! \(error.localizedDescription)"
            showingAlert = true
            print("😡 ERROR signing in: \(error.localizedDescription)")
        }
        isSigningIn = false
    }
}

#Preview {
    LoginView()
}
