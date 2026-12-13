import SwiftUI
import PhotosUI
import UIKit

/// 个人信息：头像（PhotosPicker 选图存本地）+ 昵称，保存后主页与设置同步
struct ProfileView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("nickname") private var nickname: String = ""
    @AppStorage("signature") private var signature: String = ""
    @AppStorage("avatarVersion") private var avatarVersion: Int = 0
    @AppStorage("themeColor") private var themeColor: String = "purple"

    @State private var draftNickname: String = ""
    @State private var draftSignature: String = ""
    @State private var draftAvatar: UIImage? = nil
    @State private var avatarRemoved: Bool = false
    @State private var pickerItem: PhotosPickerItem? = nil

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    avatarPreview
                        .padding(.top, 16)
                        .entrance(0)

                    PhotosPicker(selection: $pickerItem, matching: .images) {
                        Text("更换头像")
                            .font(.body)
                            .fontWeight(.medium)
                            .foregroundColor(AppTheme.from(themeColor).color)
                            .padding(.horizontal, 22)
                            .padding(.vertical, 10)
                            .nativeGlass(in: Capsule(), interactive: true)
                    }
                    .buttonStyle(PressableButtonStyle())

                    if draftAvatar != nil || (!avatarRemoved && AvatarStore.load() != nil) {
                        Button(role: .destructive) {
                            draftAvatar = nil
                            avatarRemoved = true
                        } label: {
                            Text("移除头像")
                                .font(.subheadline)
                        }
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("昵称")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .padding(.leading, 4)
                        HStack {
                            TextField("问候语里显示的名字", text: $draftNickname)
                                .autocorrectionDisabled()
                            if !draftNickname.isEmpty {
                                Button(action: { draftNickname = "" }) {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(Color(.systemGray3))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .cardStyle(padding: 16)
                        Text("留空时主页问候语显示 Subnest。")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                            .padding(.leading, 4)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("个性签名")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .padding(.leading, 4)
                        HStack {
                            TextField("一句话介绍自己（可选）", text: $draftSignature)
                                .autocorrectionDisabled()
                            if !draftSignature.isEmpty {
                                Button(action: { draftSignature = "" }) {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(Color(.systemGray3))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .cardStyle(padding: 16)
                        Text("签名会显示在主页问候语下方和设置页，留空不显示。")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                            .padding(.leading, 4)
                    }
                }
                .padding(16)
            }
            .pageBackground()
            .navigationTitle("个人信息")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { Haptics.success(); save() }
                        .fontWeight(.semibold)
                }
            }
            .onAppear {
                draftNickname = nickname
                draftSignature = signature
            }
            .onChange(of: pickerItem) { _, newItem in
                guard let newItem = newItem else { return }
                Task {
                    if let data = try? await newItem.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        await MainActor.run {
                            draftAvatar = AvatarStore.squared(image)
                            avatarRemoved = false
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var avatarPreview: some View {
        if let draftAvatar = draftAvatar {
            Image(uiImage: draftAvatar)
                .resizable()
                .scaledToFill()
                .frame(width: 104, height: 104)
                .clipShape(Circle())
        } else if avatarRemoved {
            placeholderAvatar
        } else {
            AvatarCircle(size: 104)
        }
    }

    private var placeholderAvatar: some View {
        ZStack {
            Circle().fill(AppTheme.from(themeColor).color.opacity(0.16))
            Image(systemName: "person.fill")
                .font(.system(size: 52))
                .foregroundColor(AppTheme.from(themeColor).color)
        }
        .frame(width: 104, height: 104)
    }

    private func save() {
        nickname = draftNickname.trimmingCharacters(in: .whitespaces)
        signature = draftSignature.trimmingCharacters(in: .whitespaces)
        if let draftAvatar = draftAvatar {
            AvatarStore.save(draftAvatar)
            avatarVersion += 1
        } else if avatarRemoved {
            AvatarStore.remove()
            avatarVersion += 1
        }
        dismiss()
    }
}
