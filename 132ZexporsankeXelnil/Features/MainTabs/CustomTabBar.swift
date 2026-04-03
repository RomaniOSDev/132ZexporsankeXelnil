//
//  CustomTabBar.swift
//  132ZexporsankeXelnil
//

import SwiftUI

struct CustomTabBar: View {
    @Binding var selection: Int

    var body: some View {
        HStack(spacing: 0) {
            tabButton(index: 0, title: "Home", icon: HomeTabIcon(active: selection == 0))
            tabButton(index: 1, title: "Adventure", icon: AdventureTabIcon(active: selection == 1))
            tabButton(index: 2, title: "Challenges", icon: ChallengesTabIcon(active: selection == 2))
            tabButton(index: 3, title: "Profile", icon: ProfileTabIcon(active: selection == 3))
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 12)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(AppStyle.tabBarFill)
                .shadow(color: Color.black.opacity(0.55), radius: 20, x: 0, y: 10)
                .shadow(color: Color.appPrimary.opacity(0.15), radius: 14, x: 0, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(AppStyle.cardRim, lineWidth: 1)
        )
        .padding(.horizontal, 16)
        .padding(.bottom, 10)
    }

    private func tabButton(index: Int, title: String, icon: some View) -> some View {
        Button {
            withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) {
                selection = index
            }
        } label: {
            VStack(spacing: 6) {
                icon
                    .frame(height: 22)
                Text(title)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(selection == index ? Color.appPrimary : Color.appTextSecondary)
                    .adaptiveSingleLineButtonText()
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(title))
    }
}

private struct HomeTabIcon: View {
    let active: Bool
    var body: some View {
        Canvas { context, size in
            let stroke = active ? Color.appPrimary : Color.appTextSecondary
            var roof = Path()
            roof.move(to: CGPoint(x: size.width * 0.1, y: size.height * 0.42))
            roof.addLine(to: CGPoint(x: size.width * 0.5, y: size.height * 0.12))
            roof.addLine(to: CGPoint(x: size.width * 0.9, y: size.height * 0.42))
            context.stroke(roof, with: .color(stroke), lineWidth: 2)
            let walls = CGRect(x: size.width * 0.22, y: size.height * 0.42, width: size.width * 0.56, height: size.height * 0.46)
            var bodyRect = Path(roundedRect: walls, cornerRadius: 3)
            context.stroke(bodyRect, with: .color(stroke), lineWidth: 2)
            let door = CGRect(x: size.width * 0.42, y: size.height * 0.58, width: size.width * 0.16, height: size.height * 0.3)
            context.stroke(Path(roundedRect: door, cornerRadius: 2), with: .color(Color.appAccent.opacity(active ? 1 : 0.6)), lineWidth: 1.4)
        }
        .frame(width: 30, height: 26)
    }
}

private struct AdventureTabIcon: View {
    let active: Bool
    var body: some View {
        Canvas { context, size in
            let stroke = active ? Color.appPrimary : Color.appTextSecondary
            let face = CGRect(x: size.width * 0.12, y: size.height * 0.18, width: size.width * 0.5, height: size.height * 0.64)
            var r = Path(roundedRect: face, cornerRadius: 6)
            context.stroke(r, with: .color(stroke), lineWidth: 2)
            let dot = CGSize(width: 4, height: 4)
            context.fill(Path(ellipseIn: CGRect(origin: CGPoint(x: face.midX - 2, y: face.midY - 2), size: dot)), with: .color(stroke))
            let trail = Path { p in
                p.move(to: CGPoint(x: size.width * 0.62, y: size.height * 0.72))
                p.addQuadCurve(
                    to: CGPoint(x: size.width * 0.9, y: size.height * 0.28),
                    control: CGPoint(x: size.width * 0.82, y: size.height * 0.62)
                )
            }
            context.stroke(trail, with: .color(Color.appAccent.opacity(active ? 1 : 0.55)), lineWidth: 2)
        }
        .frame(width: 34, height: 26)
    }
}

private struct ChallengesTabIcon: View {
    let active: Bool
    var body: some View {
        Canvas { context, size in
            let stroke = active ? Color.appPrimary : Color.appTextSecondary
            for offset in 0..<3 {
                let dx = CGFloat(offset) * 9
                let rect = CGRect(x: 4 + dx, y: size.height * 0.2, width: 14, height: 14)
                var p = Path(roundedRect: rect, cornerRadius: 3)
                context.stroke(p, with: .color(stroke), lineWidth: 1.6)
            }
        }
        .frame(width: 40, height: 26)
    }
}

private struct ProfileTabIcon: View {
    let active: Bool
    var body: some View {
        Canvas { context, size in
            let stroke = active ? Color.appPrimary : Color.appTextSecondary
            let head = CGRect(x: size.width * 0.35, y: 6, width: size.width * 0.3, height: size.width * 0.3)
            context.stroke(Path(ellipseIn: head), with: .color(stroke), lineWidth: 2)
            var bodyPath = Path()
            bodyPath.addArc(
                center: CGPoint(x: size.width / 2, y: size.height + 6),
                radius: size.width * 0.55,
                startAngle: .degrees(200),
                endAngle: .degrees(340),
                clockwise: false
            )
            context.stroke(bodyPath, with: .color(stroke), lineWidth: 2)
        }
        .frame(width: 32, height: 26)
    }
}
