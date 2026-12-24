package com.coinpath.app.capture

/** A payment found in a notification. [currency] is an ISO code, or "$" when the text does not say which dollar. */
data class ParsedExpense(val amountMinor: Long, val currency: String, val merchant: String?)

/**
 * Pure text rules (English and Malay). Deliberately strict: a missed payment can be typed in,
 * a wrong one erodes trust. Every result is still reviewed by the user before it is saved.
 */
object ExpenseParser {
    private fun rx(p: String) = Regex(p, RegexOption.IGNORE_CASE)

    // Codes and failures disqualify the whole notification.
    private val SECRET = rx("""\b(otp|tac|one[- ]time|verification code|security code|passcode|kod pengesahan|kode verifikasi|do not share|jangan kongsi)\b""")
    private val FAILED = rx("""\b(declined|failed|unsuccessful|not successful|rejected|cancell?ed|reversed|reversal|refund\w*|voided|insufficient|tidak berjaya|gagal|ditolak)\b""")

    // These only disqualify the sentence that carries the amount, so a trailing "you earned points" is fine.
    private val NOT_SPENT = rx("""\b(received|credited|you got|sent you|paid you|to you|money in|incoming|deposit\w*|cash ?in|reload\w*|top(ped)?[- ]?up|diterima|menerima|to your (account|wallet|e-?wallet))\b""")
    private val FUTURE = rx("""\b(will be|is due|due (on|date|by|in|today|tomorrow)|overdue|reminder|upcoming|scheduled|requests?|requested|pay now|sila bayar)\b""")
    private val PROMO = rx("""\b(promo\w*|voucher|discount|win|reward\w*|up to|offer|deal|free|rebate|cashback|claim)\b|%""")

    private val SPEND = rx("""\b(paid|payment|spent|purchase\w*|charged|debited|deducted|you(['’]ve| have)? sent|money sent|transferred to|transfer to|transaction|bayaran|pembayaran|dibayar|transaksi)\b""")
    private val BALANCE = rx("""\b(balance|bal|baki|limit|available|avail|saldo)\b[^0-9]{0,20}$""")

    private const val SYMBOLS = """RM|MYR|SGD|SG\$|S\$|USD|US\$|AUD|AU\$|A\$|CAD|CA\$|C\$|BRL|R\$|IDR|Rp|EUR|€|GBP|£|INR|₹|Rs\.?|JPY|¥|\$"""
    private const val NUMBER = """\d+(?:[.,]\d+)*"""
    private val AMOUNT = rx("""(?<![A-Za-z])($SYMBOLS) ?($NUMBER)|(?<![\d.,])($NUMBER) ?(MYR|SGD|USD|AUD|CAD|BRL|IDR|EUR|GBP|INR|JPY)\b""")

    private val SENTENCE = Regex("""(?<!\bRs\.)(?<=[.!?])\s+|\n+""")
    private val MERCHANT = rx("""\b(?:to|at|kepada|di)\s+(.+?)(?=\s+(?:on|using|via|with|from|for|ref|pada|dengan|was|is|has|berjaya|successful)\b|[,;!(]|\.(?:\s|$)|$)""")

    fun parse(title: String, body: String): ParsedExpense? {
        val all = "$title\n$body"
        if (SECRET.containsMatchIn(all) || FAILED.containsMatchIn(all)) return null
        if (PROMO.containsMatchIn(title) || NOT_SPENT.containsMatchIn(title) || FUTURE.containsMatchIn(title)) return null

        for (sentence in (body.split(SENTENCE) + title)) {
            if (NOT_SPENT.containsMatchIn(sentence) || FUTURE.containsMatchIn(sentence) || PROMO.containsMatchIn(sentence)) continue
            if (!SPEND.containsMatchIn(sentence) && !SPEND.containsMatchIn(title)) continue
            for (m in AMOUNT.findAll(sentence)) {
                if (BALANCE.containsMatchIn(sentence.substring(0, m.range.first))) continue
                val symbol = m.groupValues[1].ifEmpty { m.groupValues[4] }
                val minor = toMinor(m.groupValues[2].ifEmpty { m.groupValues[3] }) ?: continue
                return ParsedExpense(minor, iso(symbol), merchant(sentence))
            }
        }
        return null
    }

    /** The last separator is the decimal point only when one or two digits follow it. */
    private fun toMinor(raw: String): Long? {
        val cut = raw.lastIndexOfAny(charArrayOf('.', ','))
        val decimals = if (cut >= 0 && raw.length - cut - 1 <= 2) raw.substring(cut + 1) else ""
        val whole = (if (decimals.isEmpty()) raw else raw.substring(0, cut)).filter(Char::isDigit)
        if (whole.length > 10) return null
        val minor = (whole.toLongOrNull() ?: return null) * 100 + decimals.padEnd(2, '0').toLong()
        return minor.takeIf { it > 0 }
    }

    private fun iso(symbol: String) = when (symbol.uppercase().removeSuffix(".")) {
        "RM", "MYR" -> "MYR"
        "SGD", "SG$", "S$" -> "SGD"
        "USD", "US$" -> "USD"
        "AUD", "AU$", "A$" -> "AUD"
        "CAD", "CA$", "C$" -> "CAD"
        "BRL", "R$" -> "BRL"
        "IDR", "RP" -> "IDR"
        "EUR", "€" -> "EUR"
        "GBP", "£" -> "GBP"
        "INR", "₹", "RS" -> "INR"
        "JPY", "¥" -> "JPY"
        else -> "$"
    }

    /** Account and card numbers are stripped: they must never be stored. */
    private fun merchant(sentence: String): String? = MERCHANT.findAll(sentence)
        .map { it.groupValues[1].replace(Regex("""[*xX•#]*\d{4,}|\*+\d+"""), "").trim(' ', '-', ':', '.') }
        .firstOrNull { name ->
            name.any(Char::isLetter) && !name.first().isDigit() &&
                !rx("""^(you\b|your\b|RM ?\d)""").containsMatchIn(name)
        }
        ?.take(60)
}
