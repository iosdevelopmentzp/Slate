import CoreGraphics

nonisolated enum CalloutBand {
    static func rect(in full: CGRect, isStart: Bool, isEnd: Bool, gap: CGFloat = EditorMetrics.Callout.gap) -> CGRect {
        let half = gap / 2
        let top = isStart ? half : 0
        let bottom = isEnd ? half : 0
        return CGRect(x: full.minX, y: full.minY + top, width: full.width, height: max(full.height - top - bottom, 0))
    }

    static func path(_ rect: CGRect, top: CGFloat, bottom: CGFloat) -> CGPath {
        let top = min(top, rect.width / 2, rect.height / 2)
        let bottom = min(bottom, rect.width / 2, rect.height / 2)
        let path = CGMutablePath()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + top))
        path.addArc(tangent1End: CGPoint(x: rect.minX, y: rect.minY), tangent2End: CGPoint(x: rect.minX + top, y: rect.minY), radius: top)
        path.addArc(tangent1End: CGPoint(x: rect.maxX, y: rect.minY), tangent2End: CGPoint(x: rect.maxX, y: rect.minY + top), radius: top)
        path.addArc(tangent1End: CGPoint(x: rect.maxX, y: rect.maxY), tangent2End: CGPoint(x: rect.maxX - bottom, y: rect.maxY), radius: bottom)
        path.addArc(tangent1End: CGPoint(x: rect.minX, y: rect.maxY), tangent2End: CGPoint(x: rect.minX, y: rect.maxY - bottom), radius: bottom)
        path.closeSubpath()
        return path
    }
}
