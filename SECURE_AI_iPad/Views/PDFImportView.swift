import SwiftUI
import UniformTypeIdentifiers

struct PDFImportView: View {
    @EnvironmentObject var automation: AutomationController
    @EnvironmentObject var license: LicenseService

    @State private var showDocPicker = false
    @State private var importError: String? = nil
    @State private var lastPickedPDF: AIAttachment? = nil

    // Proportional length scaling inputs (e.g. 400 ft -> 500 ft)
    @State private var showScaleSheet = false
    @State private var oldLengthText = ""
    @State private var newLengthText = ""

    let onStartRequested: () -> Void
    let onSendScannedPDFToAI: (AIAttachment) -> Void
    let onOpenSettings: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                if !license.isActivated {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("License Activation Required")
                            .font(.system(size: 12.5, weight: .bold))
                            .foregroundColor(SecureTheme.amber)
                        Text("Activate your SECURE AI key in Settings so it syncs with your Cloud License Manager.")
                            .font(.system(size: 11))
                            .foregroundColor(SecureTheme.muted)
                        Button("Open License Settings") {
                            onOpenSettings()
                        }
                        .font(.system(size: 11.5, weight: .bold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(SecureTheme.amber)
                        .foregroundColor(.black)
                        .cornerRadius(7)
                    }
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(SecureTheme.amber.opacity(0.12))
                    .cornerRadius(9)
                    .overlay(RoundedRectangle(cornerRadius: 9).stroke(SecureTheme.amber.opacity(0.5), lineWidth: 1))
                }

                // Step 1: Import PDF via native UIDocumentPickerViewController (asCopy: true)
                VStack(alignment: .leading, spacing: 8) {
                    Text("1. Load Estimate PDF")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(SecureTheme.fg)

                    HStack(spacing: 8) {
                        Button {
                            showDocPicker = true
                        } label: {
                            Label("Upload PDF from Files", systemImage: "doc.badge.plus")
                                .font(.system(size: 13, weight: .semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(SecureTheme.accent)
                                .foregroundColor(.white)
                                .cornerRadius(9)
                        }

                        if automation.activeEstimate != nil {
                            Button {
                                showScaleSheet.toggle()
                            } label: {
                                Label("Scale L", systemImage: "ruler")
                                    .font(.system(size: 12, weight: .semibold))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 10)
                                    .background(SecureTheme.panel)
                                    .foregroundColor(SecureTheme.fg)
                                    .cornerRadius(9)
                            }
                        }
                    }

                    if showScaleSheet, let est = automation.activeEstimate {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Proportional Length Scaling (preserves headings, SOR codes & B/D)")
                                .font(.system(size: 11))
                                .foregroundColor(SecureTheme.muted)
                            HStack(spacing: 8) {
                                TextField("Old L (400)", text: $oldLengthText)
                                    .keyboardType(.decimalPad)
                                    .textFieldStyle(.roundedBorder)
                                Text("→").foregroundColor(SecureTheme.muted)
                                TextField("New L (500)", text: $newLengthText)
                                    .keyboardType(.decimalPad)
                                    .textFieldStyle(.roundedBorder)
                                Button("Apply") {
                                    if let o = Double(oldLengthText), let n = Double(newLengthText), o > 0, n > 0 {
                                        automation.activeEstimate = est.scaledByLength(from: o, to: n)
                                        showScaleSheet = false
                                    }
                                }
                                .font(.system(size: 12, weight: .bold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(SecureTheme.blue)
                                .foregroundColor(.white)
                                .cornerRadius(7)
                            }
                        }
                        .padding(10)
                        .background(SecureTheme.card)
                        .cornerRadius(9)
                    }

                    if let err = importError {
                        Text(err)
                            .font(.system(size: 12))
                            .foregroundColor(SecureTheme.red)
                    }
                }

                // Step 2: Preview Parsed Estimate
                if let est = automation.activeEstimate {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(est.title.isEmpty ? est.sourceName : est.title)
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(SecureTheme.fg)
                                    .lineLimit(2)
                                Text("\(est.headings.count) Headings • \(est.totalItemCount) Items • \(est.totalMeasurementCount) Meas • \(est.lumpSums.count) LS")
                                    .font(.system(size: 11))
                                    .foregroundColor(SecureTheme.muted)
                            }
                            Spacer()
                            if est.estimatedGrandTotal > 0 {
                                Text("₹\(Int(est.estimatedGrandTotal))")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(SecureTheme.green)
                            }
                        }
                        .padding(10)
                        .background(SecureTheme.card)
                        .cornerRadius(9)

                        if est.headings.isEmpty, let pdfAtt = lastPickedPDF {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("This PDF looks scanned or uses a custom table format. Send it to 100% AI Vision to extract all headings, SOR codes, and measurements automatically.")
                                    .font(.system(size: 11.5))
                                    .foregroundColor(SecureTheme.amber)
                                Button {
                                    onSendScannedPDFToAI(pdfAtt)
                                } label: {
                                    Label("Extract This PDF with 100% AI Vision", systemImage: "sparkles")
                                        .font(.system(size: 12, weight: .bold))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 9)
                                        .background(SecureTheme.violet)
                                        .foregroundColor(.white)
                                        .cornerRadius(8)
                                }
                            }
                            .padding(10)
                            .background(SecureTheme.card)
                            .cornerRadius(9)
                        }

                        ForEach(Array(est.headings.enumerated()), id: \.element.id) { hi, heading in
                            VStack(alignment: .leading, spacing: 4) {
                                Text("H\(hi + 1). \(heading.text)")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(SecureTheme.accent)
                                ForEach(heading.items) { item in
                                    HStack(alignment: .top) {
                                        Text(item.code)
                                            .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                            .foregroundColor(SecureTheme.fg)
                                        Spacer()
                                        Text("\(item.measurements.count) rows • \(String(format: "%.2f", item.totalQty)) \(item.unit)")
                                            .font(.system(size: 11))
                                            .foregroundColor(SecureTheme.muted)
                                    }
                                }
                            }
                            .padding(9)
                            .background(SecureTheme.card.opacity(0.85))
                            .cornerRadius(8)
                        }

                        if !est.lumpSums.isEmpty {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("LUMP SUMS")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(SecureTheme.amber)
                                ForEach(est.lumpSums) { ls in
                                    HStack {
                                        Text(ls.description.isEmpty ? ls.type : ls.description)
                                            .font(.system(size: 11))
                                            .foregroundColor(SecureTheme.fg)
                                        Spacer()
                                        Text("₹\(ls.amount)")
                                            .font(.system(size: 11, weight: .bold))
                                            .foregroundColor(SecureTheme.amber)
                                    }
                                }
                            }
                            .padding(9)
                            .background(SecureTheme.card.opacity(0.85))
                            .cornerRadius(8)
                        }
                    }

                    // Step 3: Verify & START
                    if !est.headings.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Toggle(isOn: $automation.isVerifiedByUser) {
                                Text("I have opened the empty SECURE estimate page on the right and verified the rows above.")
                                    .font(.system(size: 11.5))
                                    .foregroundColor(SecureTheme.fg)
                            }
                            .tint(SecureTheme.green)

                            let canStart = license.isActivated && automation.isVerifiedByUser && !automation.isRunning
                            Button {
                                onStartRequested()
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: automation.isRunning ? "hourglass" : "play.fill")
                                    Text(automation.isRunning ? "RUNNING ON SECURE..." : "START AUTO-ENTRY IN BROWSER")
                                }
                                .font(.system(size: 13.5, weight: .bold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 13)
                                .background(canStart ? SecureTheme.green : SecureTheme.panel)
                                .foregroundColor(canStart ? .black : SecureTheme.muted)
                                .cornerRadius(10)
                            }
                            .disabled(!canStart)
                        }
                        .padding(.top, 4)
                    }
                } else {
                    VStack(spacing: 8) {
                        Image(systemName: "arrow.up.doc")
                            .font(.system(size: 28))
                            .foregroundColor(SecureTheme.muted)
                        Text("Upload a SECURE Estimate PDF or switch to the 100% AI tab to generate one.")
                            .font(.system(size: 12))
                            .foregroundColor(SecureTheme.muted)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 32)
                    .background(SecureTheme.card.opacity(0.5))
                    .cornerRadius(10)
                }
            }
            .padding(12)
        }
        .sheet(isPresented: $showDocPicker) {
            DocumentPickerSheet(
                contentTypes: [.pdf, .item, .data],
                allowsMultipleSelection: false
            ) { urls in
                guard let url = urls.first else { return }
                handlePickedPDF(url)
            }
        }
    }

    private func handlePickedPDF(_ url: URL) {
        do {
            let data = try Data(contentsOf: url)
            lastPickedPDF = AIAttachment(fileName: url.lastPathComponent, mimeType: "application/pdf", data: data)
            let parsed = try PDFEstimateParser.shared.parsePDFData(data, sourceName: url.lastPathComponent)
            automation.activeEstimate = parsed
            automation.isVerifiedByUser = false
            importError = nil
            automation.appendLog("Loaded PDF: \(url.lastPathComponent) (\(parsed.headings.count) headings, \(parsed.totalItemCount) items)")
        } catch {
            importError = "Could not read PDF: \(error.localizedDescription)"
        }
    }
}
