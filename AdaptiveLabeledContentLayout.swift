//
//  AdaptiveLabeledContentLayout.swift
//  
//
//  Created by Alistair Priest on 26/12/2026.
//

import Combine
import Energy_Stats_Core
import SwiftUI

private struct AdaptiveLabeledContentLayout: Layout {
    private let horizontalSpacing: CGFloat = 8
    private let verticalSpacing: CGFloat = 4

    func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) -> CGSize {
        let labelSize = subviews[0].sizeThatFits(.unspecified)
        let contentSize = subviews[1].sizeThatFits(.unspecified)
        let availableWidth = proposal.width ?? labelSize.width + horizontalSpacing + contentSize.width

        if fitsHorizontally(labelSize: labelSize, contentSize: contentSize, width: availableWidth) {
            return CGSize(width: availableWidth, height: max(labelSize.height, contentSize.height))
        }

        return CGSize(
            width: availableWidth,
            height: labelSize.height + verticalSpacing + contentSize.height
        )
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) {
        let labelSize = subviews[0].sizeThatFits(.unspecified)
        let contentSize = subviews[1].sizeThatFits(.unspecified)

        if fitsHorizontally(labelSize: labelSize, contentSize: contentSize, width: bounds.width) {
            subviews[0].place(
                at: CGPoint(x: bounds.minX, y: bounds.midY),
                anchor: .leading,
                proposal: ProposedViewSize(labelSize)
            )
            subviews[1].place(
                at: CGPoint(x: bounds.maxX, y: bounds.midY),
                anchor: .trailing,
                proposal: ProposedViewSize(contentSize)
            )
        } else {
            subviews[0].place(
                at: bounds.origin,
                anchor: .topLeading,
                proposal: ProposedViewSize(labelSize)
            )
            subviews[1].place(
                at: CGPoint(x: bounds.maxX, y: bounds.minY + labelSize.height + verticalSpacing),
                anchor: .topTrailing,
                proposal: ProposedViewSize(contentSize)
            )
        }
    }

    private func fitsHorizontally(labelSize: CGSize, contentSize: CGSize, width: CGFloat) -> Bool {
        labelSize.width + horizontalSpacing + contentSize.width <= width
    }
}

struct AdaptiveLabeledContent<Label: View, Content: View>: View {
    private let label: Label
    private let content: Content

    init(
        @ViewBuilder content: () -> Content,
        @ViewBuilder label: () -> Label
    ) {
        self.label = label()
        self.content = content()
    }

    var body: some View {
        AdaptiveLabeledContentLayout {
            label
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
