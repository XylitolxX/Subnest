import Foundation
import UIKit
import Vision

/// 截图记账：Vision OCR 识别支付截图，提取金额与商户名猜测，预填流水表单
enum ScreenshotRecognizer {

    /// 识别图片；识别不到任何有用信息时返回 nil
    static func recognize(image: UIImage) async -> TransactionPrefill? {
        let lines = await recognizeLines(image: image)
        guard !lines.isEmpty else { return nil }

        let amount = extractAmount(from: lines)
        let merchant = guessMerchant(from: lines)
        guard amount != nil || !merchant.isEmpty else { return nil }

        var prefill = TransactionPrefill()
        prefill.amount = amount
        prefill.note = merchant
        prefill.type = guessType(from: lines)
        return prefill
    }

    // MARK: Vision OCR

    private static func recognizeLines(image: UIImage) async -> [String] {
        guard let cgImage = image.cgImage else { return [] }
        let orientation = CGImagePropertyOrientation(image.imageOrientation)

        return await withCheckedContinuation { continuation in
            // completion 与 perform 抛错二选一恢复，避免重复 resume
            let resumeOnce = ResumeOnce { lines in
                continuation.resume(returning: lines)
            }
            let request = VNRecognizeTextRequest { request, _ in
                let observations = (request.results as? [VNRecognizedTextObservation]) ?? []
                // Vision 坐标原点在左下，按 maxY 从大到小即从上到下
                let sorted = observations.sorted { $0.boundingBox.maxY > $1.boundingBox.maxY }
                let lines = sorted.compactMap { $0.topCandidates(1).first?.string }
                resumeOnce.resume(lines)
            }
            request.recognitionLevel = .accurate
            request.recognitionLanguages = ["zh-Hans", "en-US"]
            request.usesLanguageCorrection = false

            let handler = VNImageRequestHandler(cgImage: cgImage, orientation: orientation, options: [:])
            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    try handler.perform([request])
                } catch {
                    resumeOnce.resume([])
                }
            }
        }
    }

    // MARK: 金额提取

    /// 优先级：¥/￥ 标记金额 > 「x 元」> 普通两位小数；同级取最大值（支付金额通常最醒目）
    private static func extractAmount(from lines: [String]) -> Double? {
        let patterns = [
            "[¥￥]\\s*([0-9]{1,3}(?:,[0-9]{3})*(?:\\.[0-9]{1,2})?|[0-9]+(?:\\.[0-9]{1,2})?)",
            "([0-9]{1,3}(?:,[0-9]{3})*\\.[0-9]{2}|[0-9]+\\.[0-9]{2})\\s*元",
            "-?([0-9]{1,3}(?:,[0-9]{3})*\\.[0-9]{2}|[0-9]+\\.[0-9]{2})"
        ]
        for (index, pattern) in patterns.enumerated() {
            var candidates: [Double] = []
            for line in lines {
                // 普通小数那一档跳过日期/时间/订单号行，避免把年份、尾号当金额
                if index == 2 && isMetaLine(line) { continue }
                candidates.append(contentsOf: matches(of: pattern, in: line))
            }
            let valid = candidates.filter { $0 > 0 && $0 < 1_000_000 }
            if let best = valid.max() {
                return best
            }
        }
        return nil
    }

    private static func matches(of pattern: String, in text: String) -> [Double] {
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }
        let range = NSRange(text.startIndex..., in: text)
        return regex.matches(in: text, range: range).compactMap { match in
            guard match.numberOfRanges > 1,
                  let groupRange = Range(match.range(at: 1), in: text) else { return nil }
            let cleaned = text[groupRange].replacingOccurrences(of: ",", with: "")
            return Double(cleaned)
        }
    }

    private static func isMetaLine(_ line: String) -> Bool {
        let keywords = ["时间", "日期", "订单", "单号", "尾号", "流水号", "年", "月", "日", ":"]
        return keywords.contains(where: { line.contains($0) })
    }

    // MARK: 商户名与类型猜测

    private static func guessMerchant(from lines: [String]) -> String {
        let skipKeywords = [
            "支付成功", "付款成功", "交易成功", "收款成功", "转账成功",
            "账单", "金额", "时间", "订单", "微信支付", "支付宝", "付款方式",
            "收款方", "余额", "银行卡", "完成", "详情", "返回", "已支付",
            "待支付", "支付方式", "交易单号", "商户单号", "创建时间", "付款时间"
        ]
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            guard trimmed.count >= 2, trimmed.count <= 30 else { continue }
            guard trimmed.contains(where: { $0 >= "\u{4E00}" && $0 <= "\u{9FFF}" }) else { continue }
            if skipKeywords.contains(where: { trimmed.contains($0) }) { continue }
            // 含金额符号或以数字为主的行不是商户名
            if trimmed.contains("¥") || trimmed.contains("￥") { continue }
            let digitCount = trimmed.filter { $0.isNumber }.count
            if digitCount * 2 > trimmed.count { continue }
            return trimmed
        }
        return ""
    }

    private static func guessType(from lines: [String]) -> TxType {
        let joined = lines.joined(separator: " ")
        if joined.contains("退款") || joined.contains("退货") {
            return .refund
        }
        if joined.contains("收款成功") || joined.contains("到账") || joined.contains("收入") {
            return .income
        }
        return .expense
    }
}

private extension CGImagePropertyOrientation {
    init(_ orientation: UIImage.Orientation) {
        switch orientation {
        case .up: self = .up
        case .down: self = .down
        case .left: self = .left
        case .right: self = .right
        case .upMirrored: self = .upMirrored
        case .downMirrored: self = .downMirrored
        case .leftMirrored: self = .leftMirrored
        case .rightMirrored: self = .rightMirrored
        @unknown default: self = .up
        }
    }
}

/// 线程安全的一次性回调，防止 continuation 重复恢复
private final class ResumeOnce {
    private let lock = NSLock()
    private var done = false
    private let action: ([String]) -> Void

    init(action: @escaping ([String]) -> Void) {
        self.action = action
    }

    func resume(_ lines: [String]) {
        lock.lock()
        defer { lock.unlock() }
        guard !done else { return }
        done = true
        action(lines)
    }
}
