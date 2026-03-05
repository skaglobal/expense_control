import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

import 'package:personal_finance_tower/core/models/account.dart';
import 'package:personal_finance_tower/core/models/obligation.dart';
import 'package:personal_finance_tower/core/models/investment.dart';

class PdfSummaryService {
  /// Generates and previews/saves the financial summary PDF.
  static Future<void> generateAndShare({
    required BuildContext context,
    required List<Account> accounts,
    required List<Obligation> obligations,
    required List<Investment> investments,
    required String currency,
  }) async {
    final doc = pw.Document();

    // ---- computed metrics ------------------------------------------------
    final netWorth =
        accounts.fold(0.0, (sum, a) => sum + a.currentBalance);
    final liquidCash = accounts
        .where((a) => a.isLiquid)
        .fold(0.0, (sum, a) => sum + a.currentBalance);
    final totalDebt = accounts
        .where((a) =>
            (a.type == AccountType.loan || a.type == AccountType.credit) &&
            a.currentBalance < 0)
        .fold(0.0, (sum, a) => sum + a.currentBalance.abs());

    double thirtyDayObl = 0.0;
    final now = DateTime.now();
    final in30 = now.add(const Duration(days: 30));
    for (final o in obligations.where((o) => o.isActive)) {
      switch (o.frequency) {
        case ObligationFrequency.monthly:
          thirtyDayObl += o.amount;
          break;
        case ObligationFrequency.quarterly:
        case ObligationFrequency.yearly:
          if (_dueFalls(now, in30, o.dueDay)) thirtyDayObl += o.amount;
          break;
      }
    }

    final runway =
        thirtyDayObl > 0 ? liquidCash / thirtyDayObl : double.infinity;

    final totalInvestmentValue =
        investments.fold(0.0, (sum, i) => sum + i.marketValue);

    final timestamp = DateFormat('MMMM d, yyyy – HH:mm').format(now);
    final currencyFormat = NumberFormat.currency(
      symbol: _symbol(currency),
      decimalDigits: 2,
    );

    // ---- theme colours ---------------------------------------------------
    const primary = PdfColor.fromInt(0xFF4A6FA5);
    const lightGrey = PdfColor.fromInt(0xFFF4F6F9);
    const darkText = PdfColor.fromInt(0xFF1C2B3A);
    const mutedText = PdfColor.fromInt(0xFF6B7C93);
    const divider = PdfColor.fromInt(0xFFDDE3EC);

    // ---- build PDF -------------------------------------------------------
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context ctx) => [
          // Header
          pw.Container(
            padding: const pw.EdgeInsets.all(24),
            decoration: pw.BoxDecoration(
              color: primary,
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(12)),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Financial Summary',
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.white,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Personal Finance Control Tower',
                      style: pw.TextStyle(
                        fontSize: 12,
                        color: const PdfColor.fromInt(0xB3FFFFFF),
                      ),
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      'Generated on',
                      style: pw.TextStyle(
                          fontSize: 10, color: const PdfColor.fromInt(0xB3FFFFFF)),
                    ),
                    pw.Text(
                      timestamp,
                      style: pw.TextStyle(
                        fontSize: 11,
                        color: PdfColors.white,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          pw.SizedBox(height: 24),

          // Key Metrics Grid ------------------------------------------------
          _sectionTitle('Key Metrics', darkText),
          pw.SizedBox(height: 10),

          pw.GridView(
            crossAxisCount: 3,
            childAspectRatio: 2.5,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            children: [
              _metricCard('Net Worth',
                  currencyFormat.format(netWorth), primary, PdfColors.white),
              _metricCard('Liquid Cash',
                  currencyFormat.format(liquidCash), const PdfColor.fromInt(0xFF1565C0), PdfColors.white),
              _metricCard('Total Debt',
                  currencyFormat.format(totalDebt), const PdfColor.fromInt(0xFFC62828), PdfColors.white),
              _metricCard('30-Day Obligations',
                  currencyFormat.format(thirtyDayObl), const PdfColor.fromInt(0xFFE65100), PdfColors.white),
              _metricCard(
                'Runway',
                runway.isInfinite
                    ? '∞ months'
                    : '${runway.toStringAsFixed(1)} months',
                const PdfColor.fromInt(0xFF2E7D32),
                PdfColors.white,
              ),
              _metricCard('Investment Value',
                  currencyFormat.format(totalInvestmentValue), const PdfColor.fromInt(0xFF4A148C), PdfColors.white),
            ],
          ),

          pw.SizedBox(height: 24),

          // Accounts -------------------------------------------------------
          if (accounts.isNotEmpty) ...[
            _sectionTitle('Accounts', darkText),
            pw.SizedBox(height: 8),
            _table(
              headers: ['Account', 'Type', 'Currency', 'Balance', 'Liquid'],
              rows: accounts
                  .map((a) => [
                        a.name,
                        a.type.displayName,
                        a.currency,
                        currencyFormat.format(a.currentBalance),
                        a.isLiquid ? 'Yes' : 'No',
                      ])
                  .toList(),
              headerColor: primary,
              altRowColor: lightGrey,
              textColor: darkText,
              mutedText: mutedText,
              divider: divider,
            ),
            pw.SizedBox(height: 24),
          ],

          // Obligations ----------------------------------------------------
          if (obligations.isNotEmpty) ...[
            _sectionTitle('Obligations', darkText),
            pw.SizedBox(height: 8),
            _table(
              headers: [
                'Name',
                'Frequency',
                'Amount',
                'Currency',
                'Due Day',
                'Active'
              ],
              rows: obligations
                  .map((o) => [
                        o.name,
                        o.frequency.displayName,
                        currencyFormat.format(o.amount),
                        o.currency,
                        '${o.dueDay}',
                        o.isActive ? 'Yes' : 'No',
                      ])
                  .toList(),
              headerColor: primary,
              altRowColor: lightGrey,
              textColor: darkText,
              mutedText: mutedText,
              divider: divider,
            ),
            pw.SizedBox(height: 24),
          ],

          // Investments ----------------------------------------------------
          if (investments.isNotEmpty) ...[
            _sectionTitle('Investments', darkText),
            pw.SizedBox(height: 8),
            _table(
              headers: [
                'Name',
                'Symbol',
                'Qty',
                'Market Value',
                'Gain/Loss',
                'Return %'
              ],
              rows: investments
                  .map((i) => [
                        i.name,
                        i.symbol,
                        i.quantity.toStringAsFixed(2),
                        currencyFormat.format(i.marketValue),
                        '${i.gainLoss >= 0 ? '+' : ''}${currencyFormat.format(i.gainLoss)}',
                        '${i.gainLossPercentage >= 0 ? '+' : ''}${i.gainLossPercentage.toStringAsFixed(2)}%',
                      ])
                  .toList(),
              headerColor: primary,
              altRowColor: lightGrey,
              textColor: darkText,
              mutedText: mutedText,
              divider: divider,
            ),
          ],

          pw.SizedBox(height: 32),

          // Footer
          pw.Divider(color: divider),
          pw.SizedBox(height: 6),
          pw.Text(
            'This report is for informational purposes only. Data is stored locally and not synced.',
            style: pw.TextStyle(fontSize: 9, color: mutedText),
          ),
        ],
      ),
    );

    // Show print/save dialog
    await Printing.layoutPdf(
      onLayout: (_) async => doc.save(),
      name: 'financial_summary_${DateFormat('yyyyMMdd_HHmm').format(now)}.pdf',
    );
  }

  // ---- helpers -----------------------------------------------------------

  static bool _dueFalls(DateTime start, DateTime end, int dueDay) {
    DateTime cursor = DateTime(start.year, start.month, 1);
    while (cursor.isBefore(end)) {
      final lastDay = DateTime(cursor.year, cursor.month + 1, 0).day;
      final due = DateTime(cursor.year, cursor.month,
          dueDay.clamp(1, lastDay));
      if (!due.isBefore(start) && due.isBefore(end)) return true;
      cursor = DateTime(cursor.year, cursor.month + 1, 1);
    }
    return false;
  }

  static pw.Widget _sectionTitle(String title, PdfColor color) {
    return pw.Text(
      title,
      style: pw.TextStyle(
        fontSize: 16,
        fontWeight: pw.FontWeight.bold,
        color: color,
      ),
    );
  }

  static pw.Widget _metricCard(
      String label, String value, PdfColor bg, PdfColor fg) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: pw.BoxDecoration(
        color: bg,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        mainAxisAlignment: pw.MainAxisAlignment.center,
        children: [
          pw.Text(label,
              style: pw.TextStyle(fontSize: 9, color: fg.shade(.8))),
          pw.SizedBox(height: 4),
          pw.Text(value,
              style: pw.TextStyle(
                  fontSize: 13, fontWeight: pw.FontWeight.bold, color: fg)),
        ],
      ),
    );
  }

  static pw.Widget _table({
    required List<String> headers,
    required List<List<String>> rows,
    required PdfColor headerColor,
    required PdfColor altRowColor,
    required PdfColor textColor,
    required PdfColor mutedText,
    required PdfColor divider,
  }) {
    return pw.Table(
      border: pw.TableBorder.all(color: divider, width: 0.5),
      columnWidths: {
        for (int i = 0; i < headers.length; i++)
          i: const pw.FlexColumnWidth(),
      },
      children: [
        // Header row
        pw.TableRow(
          decoration: pw.BoxDecoration(color: headerColor),
          children: headers
              .map(
                (h) => pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(
                      horizontal: 8, vertical: 6),
                  child: pw.Text(
                    h,
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.white,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        // Data rows
        ...rows.asMap().entries.map((entry) {
          final isAlt = entry.key.isEven;
          return pw.TableRow(
            decoration: pw.BoxDecoration(
                color: isAlt ? altRowColor : PdfColors.white),
            children: entry.value
                .map(
                  (cell) => pw.Padding(
                    padding: const pw.EdgeInsets.symmetric(
                        horizontal: 8, vertical: 5),
                    child: pw.Text(
                      cell,
                      style: pw.TextStyle(fontSize: 9, color: textColor),
                    ),
                  ),
                )
                .toList(),
          );
        }),
      ],
    );
  }

  static String _symbol(String code) {
    switch (code) {
      case 'EUR':
        return '€';
      case 'GBP':
        return '£';
      case 'INR':
        return '₹';
      case 'JPY':
        return '¥';
      default:
        return '\$';
    }
  }
}
