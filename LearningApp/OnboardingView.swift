//
//  OnboardingView.swift
//  LearningApp
//
//  Created by Noor Alhassani on 05/05/1447 AH.
//

//
import SwiftUI

struct OnboardingView: View {
    @State private var learningTopic: String = "Swift"
    @State private var selectedDuration: DurationOption = .week

    var body: some View {
        ZStack {
            // MARK: - Background with Liquid Glass effect
            LinearGradient(
                colors: [Color.black, Color(red: 0.07, green: 0.04, blue: 0.02)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 28) {
                Spacer()

                // MARK: - App Icon Bubble with Glass
                ZStack {
                    Circle()
                        .fill(.ultraThinMaterial) // Glass effect
                        .frame(width: 100, height: 100)
                        .overlay(
                            Circle().stroke(Color.orange.opacity(0.5), lineWidth: 1.5)
                        )

                    Image(systemName: "flame.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.orange)
                }

                // MARK: - Welcome Texts
                VStack(spacing: 6) {
                    Text("Hello Learner")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)

                    Text("This app will help you learn everyday!")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }

                // MARK: - TextField
                VStack(alignment: .leading, spacing: 8) {
                    Text("I want to learn")
                        .font(.subheadline)
                        .foregroundColor(.gray)

                    TextField("Enter topic", text: $learningTopic)
                        .padding()
                        .background(.ultraThinMaterial)
                        .cornerRadius(12)
                        .foregroundColor(.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                        )
                }
                .padding(.horizontal, 24)

                // MARK: - Duration Options
                VStack(alignment: .leading, spacing: 10) {
                    Text("I want to learn it in a")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .padding(.leading, 24)

                    HStack(spacing: 12) {
                        ForEach(DurationOption.allCases, id: \.self) { option in
                            Button(action: {
                                selectedDuration = option
                            }) {
                                Text(option.rawValue.capitalized)
                                    .fontWeight(.semibold)
                                    .padding(.vertical, 10)
                                    .padding(.horizontal, 20)
                                    .background(
                                        Group {
                                            if selectedDuration == option {
                                                Color.orange
                                            } else {
                                                Color.clear.background(.ultraThinMaterial)
                                            }
                                        }
                                    )
                                    .cornerRadius(25)
                                    .foregroundColor(.white)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 25)
                                            .stroke(Color.white.opacity(0.1), lineWidth: 1)
                                    )
                            }
                        }
                    }
                }

                Spacer()

                // MARK: - Start Button
                Button(action: {
                    print("Start Learning: \(learningTopic) for \(selectedDuration.rawValue)")
                }) {
                    Text("Start learning")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.orange)
                        .cornerRadius(30)
                        .padding(.horizontal, 50)
                        .foregroundColor(.white)
                }

                Spacer()
            }
        }
    }
}

// MARK: - Duration Enum
enum DurationOption: String, CaseIterable {
    case week, month, year
}

#Preview {
    OnboardingView()
}
