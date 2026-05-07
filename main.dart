import 'dart:html';
import 'dart:math';

String formatRupiah(num number) {
  String s = number.round().toString();
  String result = '';
  int count = 0;
  for (int i = s.length - 1; i >= 0; i--) {
    count++;
    result = s[i] + result;
    if (count % 3 == 0 && i != 0) result = '.$result';
  }
  return 'Rp $result';
}

String normalizeIntegerInput(String value) {
  return value.replaceAll(RegExp(r'[^0-9]'), '');
}

String normalizeDecimalInput(String value) {
  String sanitized = value.replaceAll(',', '.');
  String cleaned = sanitized.split('').where((c) => RegExp(r'[0-9.]').hasMatch(c)).join();
  if (!cleaned.contains('.')) return cleaned;
  int firstDot = cleaned.indexOf('.');
  return cleaned.substring(0, firstDot + 1) + cleaned.substring(firstDot + 1).replaceAll('.', '');
}

String formatThousands(String value) {
  String digits = value.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) return '';
  String result = '';
  int count = 0;
  for (int i = digits.length - 1; i >= 0; i--) {
    count++;
    result = digits[i] + result;
    if (count % 3 == 0 && i != 0) result = '.$result';
  }
  return result;
}

String padRight(String text, int length) {
  return text.length < length ? text + ' ' * (length - text.length) : text;
}

String padLeft(String text, int length) {
  return text.length < length ? ' ' * (length - text.length) + text : text;
}

void main() {
  InputElement? inputPlafond = querySelector('#plafond') as InputElement?;
  InputElement? inputBunga = querySelector('#bunga') as InputElement?;
  InputElement? inputTenor = querySelector('#tenor') as InputElement?;

  inputPlafond?.onInput.listen((_) {
    inputPlafond.value = formatThousands(inputPlafond.value ?? '');
  });
  inputTenor?.onInput.listen((_) {
    inputTenor.value = formatThousands(inputTenor.value ?? '');
  });

  // Pasang mata-mata di tombol HTML
  querySelector('#btn-hitung')?.onClick.listen((_) => eksekusiHitung());
}

void eksekusiHitung() {
  // Tangkap semua inputan user dari HTML
  InputElement inputPlafond = querySelector('#plafond') as InputElement;
  InputElement inputBunga = querySelector('#bunga') as InputElement;
  InputElement inputTenor = querySelector('#tenor') as InputElement;
  SelectElement selectMetode = querySelector('#metode') as SelectElement;
  PreElement areaOutput = querySelector('#output') as PreElement;

  double p = double.tryParse(normalizeIntegerInput(inputPlafond.value ?? '0')) ?? 0;
  double rYearly = double.tryParse(normalizeDecimalInput(inputBunga.value ?? '0')) ?? 0;
  int n = int.tryParse(normalizeIntegerInput(inputTenor.value ?? '0')) ?? 0;
  bool isAnuitas = selectMetode.value == '1';

  if (p <= 0 || rYearly <= 0 || n <= 0) {
    areaOutput.text = 'Input tidak valid. Kalkulator menolak bekerja dengan angka gaib. 🗿';
    return;
  }

  double rMonthly = (rYearly / 100) / 12;
  double totalInterest = 0;
  double monthlyTotal = 0;
  List<Map<String, dynamic>> schedule = [];

  if (!isAnuitas) {
    double interestMonthly = p * rMonthly;
    double principalMonthly = p / n;
    monthlyTotal = principalMonthly + interestMonthly;
    double remainingBalance = p;

    for (int i = 1; i <= n; i++) {
      remainingBalance -= principalMonthly;
      schedule.add({
        'month': i,
        'principal': principalMonthly,
        'interest': interestMonthly,
        'total': monthlyTotal,
        'remaining': max(0.0, remainingBalance)
      });
      totalInterest += interestMonthly;
    }
  } else {
    monthlyTotal = p * (rMonthly * pow(1 + rMonthly, n)) / (pow(1 + rMonthly, n) - 1);
    double remainingBalance = p;

    for (int i = 1; i <= n; i++) {
      double interestThisMonth = remainingBalance * rMonthly;
      double principalThisMonth = monthlyTotal - interestThisMonth;
      remainingBalance -= principalThisMonth;

      schedule.add({
        'month': i,
        'principal': principalThisMonth,
        'interest': interestThisMonth,
        'total': monthlyTotal,
        'remaining': max(0.0, remainingBalance)
      });
      totalInterest += interestThisMonth;
    }
  }

  // Rakit teks output seperti di terminal
  StringBuffer buffer = StringBuffer();
  buffer.writeln('--- RINGKASAN SIMULASI ---');
  buffer.writeln('Metode             : ${isAnuitas ? "Anuitas" : "Flat"}');
  buffer.writeln('Angsuran / Bulan   : ${formatRupiah(monthlyTotal)}');
  buffer.writeln('Total Bunga        : ${formatRupiah(totalInterest)}');
  buffer.writeln('Total Pengembalian : ${formatRupiah(p + totalInterest)}');
  buffer.writeln('--------------------------\n');

  buffer.writeln('JADWAL AMORTISASI');
  buffer.writeln('${padRight("Bulan", 7)} | ${padLeft("Pokok", 15)} | ${padLeft("Bunga", 15)} | ${padLeft("Total", 15)} | ${padLeft("Sisa", 15)}');
  buffer.writeln('-' * 77);

  for (var item in schedule) {
    buffer.writeln('${padRight(item['month'].toString(), 7)} | '
        '${padLeft(formatRupiah(item['principal']), 15)} | '
        '${padLeft(formatRupiah(item['interest']), 15)} | '
        '${padLeft(formatRupiah(item['total']), 15)} | '
        '${padLeft(formatRupiah(item['remaining']), 15)}');
  }
  buffer.writeln('-' * 77);
  buffer.writeln('Penting: Ini cuma hitungan matematis kasar. Biaya admin, provisi, dan asuransi urusan nanti. ☕');

  // Lempar teksnya ke layar HTML
  areaOutput.text = buffer.toString();
}