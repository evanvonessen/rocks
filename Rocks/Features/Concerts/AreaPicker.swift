import RocksCore
import SwiftUI

struct AreaPicker: View {
  @Environment(ShowLibrary.self) private var library
  @Environment(\.dismiss) private var dismiss
  @State private var areas: Set<String> = []
  @State private var travel = false

  var body: some View {
    NavigationStack {
      List {
        Section {
          ForEach(library.cities, id: \.self) { city in
            Button {
              if !areas.insert(city).inserted { areas.remove(city) }
            } label: {
              HStack {
                Text(city).foregroundStyle(.primary)
                Spacer()
                Image(systemName: areas.contains(city) ? "checkmark.circle.fill" : "circle")
                  .foregroundStyle(areas.contains(city) ? Palette.lime : Palette.quiet)
              }
              .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityValue(areas.contains(city) ? "Selected" : "Off")
          }
        } header: {
          Text("Where do you go to shows?")
        } footer: {
          Text("Choose one or more cities. Leave all unchecked to see every area.")
        }

        Section {
          Toggle("Worth the trip", isOn: $travel)
            .tint(Palette.lime)
        } footer: {
          Text("Include standout matches outside your areas in For You.")
        }
      }
      .navigationTitle("Concert areas")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button("Cancel") { dismiss() }
        }
        ToolbarItem(placement: .confirmationAction) {
          Button("Done") { save() }
        }
      }
    }
    .onAppear {
      areas = library.preferences.areas
      travel = library.preferences.allowTravel
    }
  }

  private func save() {
    library.update {
      $0.areas = areas
      $0.allowTravel = travel
    }
    dismiss()
  }
}
