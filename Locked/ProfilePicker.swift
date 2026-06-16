//
//  ProfilePicker.swift
//  Locked
//
//  Created by Brandon Scott on 2025-06-11.
//

import SwiftUI
import FamilyControls

enum LockedAccessibility {
    case canUpgrade
    case requiresNFC
}

struct ProfilesPicker: View {
    @ObservedObject var profileManager: ProfileManager
    @State private var editingProfile: Profile?
    var isLocked: Bool = false
    var onLockedProfileTap: ((Profile) -> Void)? = nil

    var body: some View {
        VStack {
            Text("Profiles")
                .font(.headline)
                .padding(.horizontal)
                .padding(.top)

            Text(isLocked ? "Tap to increase restrictions" : "Long Press A Profile To Edit")
                .font(.subheadline)
                .foregroundColor(Color(.darkGray))
                .padding(.horizontal)
                .padding(.bottom, 8)

            HStack(spacing: 30) {
                ForEach(profileManager.profiles) { profile in
                    let accessibility = lockedAccessibility(for: profile)
                    ProfileCell(
                        profile: profile,
                        isSelected: profile.id == profileManager.currentProfileId,
                        lockedAccessibility: accessibility
                    )
                    .onTapGesture {
                        if isLocked {
                            onLockedProfileTap?(profile)
                        } else {
                            profileManager.setCurrentProfile(id: profile.id)
                        }
                    }
                    .onLongPressGesture {
                        if !isLocked {
                            editingProfile = profile
                        }
                    }
                }
            }

            Spacer()
        }
        .frame(maxWidth: .infinity)
        .background(Color("ProfileSectionBackground"))
        .sheet(item: $editingProfile) { profile in
            ProfileFormView(profile: profile, profileManager: profileManager) {
                editingProfile = nil
            }
        }
    }

    private func lockedAccessibility(for profile: Profile) -> LockedAccessibility? {
        guard isLocked, profile.id != profileManager.currentProfileId else { return nil }
        return profile.isMoreRestrictive(than: profileManager.currentProfile)
            ? .canUpgrade
            : .requiresNFC
    }
}

struct ProfileCellBase: View {
    let name: String
    let icon: String
    let appsBlocked: Int?
    let categoriesBlocked: Int?
    let isSelected: Bool
    var isDashed: Bool = false
    var hasDivider: Bool = true
    var lockedAccessibility: LockedAccessibility? = nil

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 30, height: 30)
            if hasDivider {
                Divider().padding(2)
            }
            Text(name)
                .font(.caption)
                .fontWeight(.medium)
                .lineLimit(1)

            if let apps = appsBlocked, let categories = categoriesBlocked {
                Text("A: \(apps) | C: \(categories)")
                    .font(.system(size: 10))
            }
        }
        .frame(width: 90, height: 90)
        .padding(2)
        .background(isSelected ? Color.blue.opacity(0.3) : Color.secondary.opacity(0.2))
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(
                    isSelected ? Color.blue : (isDashed ? Color.secondary : Color.clear),
                    style: StrokeStyle(lineWidth: 2, dash: isDashed ? [5] : [])
                )
        )
        .overlay(alignment: .topTrailing) {
            if lockedAccessibility == .canUpgrade {
                Image(systemName: "chevron.up.circle.fill")
                    .foregroundColor(.green)
                    .font(.caption)
                    .offset(x: 4, y: -4)
            } else if lockedAccessibility == .requiresNFC {
                Image(systemName: "lock.fill")
                    .foregroundColor(.secondary)
                    .font(.caption)
                    .offset(x: 4, y: -4)
            }
        }
        .opacity(lockedAccessibility == .requiresNFC ? 0.5 : 1.0)
    }
}

struct ProfileCell: View {
    let profile: Profile
    let isSelected: Bool
    var lockedAccessibility: LockedAccessibility? = nil

    var body: some View {
        ProfileCellBase(
            name: profile.name,
            icon: profile.icon,
            appsBlocked: profile.appTokens.count,
            categoriesBlocked: profile.categoryTokens.count,
            isSelected: isSelected,
            lockedAccessibility: lockedAccessibility
        )
    }
}
