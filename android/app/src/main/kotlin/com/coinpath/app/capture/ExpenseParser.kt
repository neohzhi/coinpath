package com.coinpath.app.capture

/** A payment found in a notification. [currency] is an ISO code, or "$" when the text does not say which dollar. */
data class ParsedExpense(val amountMinor: Long, val currency: String, val merchant: String?)

/**
 * Pure text rules (English, Malay, Indonesian). Strict enough to avoid false positives on
 * OTPs, balances, incoming transfers, and promos, while covering real-world bank, card,
 * QR, DuitNow, and e-wallet payment formats. Every result is still reviewed by the user.
 */
object ExpenseParser {
    private fun rx(p: String) = Regex(p, RegexOption.IGNORE_CASE)

    private const val SYMBOLS =
        """RM|MYR|SGD|SG\$|S\$|USD|US\$|AUD|AU\$|A\$|CAD|CA\$|C\$|NZD|NZ\$|HKD|HK\$|TWD|NT\$|BRL|R\$|IDR|Rp|EUR|€|GBP|£|INR|₹|Rs\.?|JPY|CNY|¥|THB|฿|PHP|₱|VND|₫|KRW|₩|\$"""
    private const val ISO_SUFFIX =
        """MYR|SGD|USD|AUD|CAD|NZD|HKD|TWD|BRL|IDR|EUR|GBP|INR|JPY|CNY|THB|PHP|VND|KRW"""
    private const val NUMBER = """\d+(?:[.,]\d+)*"""

    // Codes, failures, and questions disqualify the whole notification.
    private val SECRET = rx(
        """\b(otp|tac|one[- ]time|verification code|security code|passcode|pin code|kod pengesahan|kode verifikasi|do not share|jangan kongsi)\b""",
    )
    private val FAILED = rx(
        """\b(declined|failed|unsuccessful|not successful|rejected|cancell?ed|reversed|reversal|refund\w*|voided|insufficient|tidak berjaya|belum berjaya|could not|couldn['’]t|unable to|gagal|ditolak(?!\s+(?:daripada|dari)\b)|dibatalkan)\b""",
    )

    // These disqualify the sentence that carries the amount (or the whole notification if in title).
    private val NOT_SPENT = rx(
        """\b(received|credited|you got|sent you|paid you|transferred\s+(?:[\w.,€£¥₹₱฿₫₩$\s]{0,20}\s+)?to you|to you\b|(?:transfer|payment)\b.{0,40}\bfrom\b.{0,40}\b(?:arrived|received)|money in|you(?:['’]ve| have)? been paid|from\b.{0,30}\bto (?:your )?e-?wallet|incoming|deposit\w*|cash ?in|reload\w*|top(ped)?[- ]?up|diterima|menerima|dikreditkan|to your (?:account|wallet|e-?wallet|card)|into your (?:account|wallet|e-?wallet|bank)|ke akaun anda|ke dompet anda)\b""",
    )
    private val FUTURE = rx(
        """\b(will be|is due|due (?:on|date|by|in|today|tomorrow)|overdue|reminder|upcoming|scheduled|requests?|requested|pay now|pending|not (?:yet )?(?:been )?paid|been set up|to avoid|before \d|belum|perlu dibayar|sila bayar|akan ditolak|peringatan)\b""",
    )

    // Hard promo phrases always disqualify; soft promo words only disqualify when no completed spend verb is present.
    private val PROMO_HARD = rx(
        """\bwin\s+(?:up\b|a\b|an\b|prizes?\b|RM\s?\d)|\b(?:offer|deal)\s*[:!]|\b(promo\w*|up to|from only|as low as|claim\b|on your next|off your next|enjoy\s+\d+%|save\s+\d+%)\b""",
    )
    private val PROMO_SOFT = rx("""\b(voucher|discount|reward\w*|free|rebate|cashback|win|offer|deal)\b|%""")

    // Strong completed-spend verbs that override soft promo words like "6% SST" or "earned reward points".
    private val COMPLETED_SPEND = rx(
        """\b(paid|spent|purchase\w*|charged|debited|deducted|withdrawn|you(['’]ve| have)?\s+(?:sent|transferred|paid|spent)|money sent|transferred|membayar|dibayar|ditolak\s+(?:daripada|dari)|terpotong)\b""",
    )

    // Broader spend / payment cues (title or sentence).
    private val SPEND = rx(
        """\b(paid|payment|scan\s*&\s*pay|qr\s*pay|tap\s*&\s*pay|bill\s*pay|auto[- ]?pay|e[- ]?pay|duitnow\s*pay|spent|purchase\w*|charged|debit(?:ed)?|deduct(?:ed)?|withdrawn|withdrawal|you(['’]ve| have)?\s+(?:sent|transferred|paid|spent)|money sent|transferred|transfer\s+(?:to|of)|duitnow\s+transfer|transaction|card\s+(?:ending\s+(?:in\s+)?[*xX•]*\s?\d{4}\s+)?(?:(?:was|has\s+been)\s+)?used\s+(?:for|at)|bayaran|pembayaran|membayar|dibayar|ditolak\s+(?:daripada|dari)|pemindahan|pindahan|transaksi|pembelian)\b""",
    )

    // A verb-less card tap alert, matched as a whole so that a card or reference number
    // mentioned inside an advert or account notice never counts as a payment.
    private val CARD_TAP = rx(
        """^(?:$SYMBOLS)[\s\u00A0]?$NUMBER\s*(?:[·•|,-]|with)\s*(?:visa|mastercard|amex|mydebit)(?:\s*(?:[•*.]+|ending(?:\s+in)?))?\s*\d{4}\.?$""",
    )

    // DuitNow QR alerts may have no verb. Only money going "to" someone counts, so that
    // collections ("from Ali") and adverts for the QR itself do not.
    private val DUITNOW_QR = rx("""\bduitnow\s*qr\b""")
    private val AMOUNT_TO = rx(
        """^(?:duitnow\s*qr\s*[:–-]?\s*)?(?:$SYMBOLS)[\s\u00A0]?$NUMBER\s+(?:to|kepada|ke)\s""",
    )

    private val BALANCE = rx("""\b(balance|bal|baki|limit|available|avail|saldo)\b[^0-9]{0,20}$""")
    private val AFTER_PROMO_AMOUNT = rx("""^\s*(?:voucher|cashback|rebate|discount|off|points?|pts|coins?)\b""")

    private val AMOUNT = rx(
        """(?<![A-Za-z])($SYMBOLS)[\s\u00A0]?($NUMBER)|(?<![\d.,])($NUMBER)[\s\u00A0]?($ISO_SUFFIX)\b""",
    )

    private val SENTENCE = rx("""(?<!\bRs\.)(?<!\bSdn\.)(?<=[.!?])\s+|\n+""")
    private val MERCHANT = rx(
        """\b(?:to|at|kepada|di|ke)\s+(.+?)(?=\s+(?:on|using|via|with|from|for|ref(?:erence)?|trx|txn|pada|dengan|melalui|was|is|has|berjaya|successful|completed|approved|incl\.?|and\s+(?:earned|got|received|saved)|dan\s+(?:memperoleh|mendapat))\b|\s+at\s+\d{1,2}[:.]\d|[,;!(]|(?<!\bSdn)\.(?:\s|$)|$)""",
    )
    private val BAD_MERCHANT = rx("""^(?:you\b|your\b|anda\b|akaun\b|account\b|wallet\b|e-?wallet\b|a/c\b|RM[\s\u00A0]?\d)""")
    // Shops such as "99 Speedmart" and "7-Eleven" start with a number; dates and times do not count.
    private val NUMBERED_NAME = rx("""^\d{1,3}[- ]?(?!(?:jan(?:uary|uari)?|feb(?:ruary|ruari)?|mar(?:ch)?|apr(?:il)?|may|mei|mac|june?|july?|julai|aug(?:ust)?|ogos|sept?(?:ember)?|o[ck]t(?:ober)?|nov(?:ember)?|de[cs](?:ember)?|dis(?:ember)?)\b)[A-Za-z]{4,}""")
    private val CARD_OR_REF_DIGITS = rx("""[*xX•#]*\d{4,}|\*+\d+|\bref(?:erence)?\b(?:\s*(?:no\.?)?\s*[:#]\s*|\s+(?=[A-Za-z-]*\d))[A-Za-z0-9-]+""")

    fun parse(title: String, body: String): ParsedExpense? {
        val cleanTitle = title.trim()
        val cleanBody = body.trim()
        if (cleanTitle.isEmpty() && cleanBody.isEmpty()) return null

        val all = "$cleanTitle\n$cleanBody"
        if (SECRET.containsMatchIn(all) || FAILED.containsMatchIn(all)) return null
        if (NOT_SPENT.containsMatchIn(cleanTitle) || FUTURE.containsMatchIn(cleanTitle)) return null
        if (PROMO_HARD.containsMatchIn(cleanTitle)) return null
        if (PROMO_SOFT.containsMatchIn(cleanTitle) && !COMPLETED_SPEND.containsMatchIn(all)) return null

        val titleHasSpend = SPEND.containsMatchIn(cleanTitle)
        val isCardTap = CARD_TAP.matches(cleanBody)
        val isDuitNowQr = DUITNOW_QR.containsMatchIn(all)

        for (sentence in (cleanBody.split(SENTENCE) + cleanTitle)) {
            val s = sentence.trim()
            if (s.isEmpty() || s.contains('?')) continue
            if (NOT_SPENT.containsMatchIn(s) || FUTURE.containsMatchIn(s) || PROMO_HARD.containsMatchIn(s)) continue

            val sentenceHasCompletedSpend = COMPLETED_SPEND.containsMatchIn(s)
            if (PROMO_SOFT.containsMatchIn(s) && !sentenceHasCompletedSpend) continue
            if (
                !SPEND.containsMatchIn(s) && !titleHasSpend && !isCardTap &&
                !(isDuitNowQr && AMOUNT_TO.containsMatchIn(s))
            ) {
                continue
            }

            for (m in AMOUNT.findAll(s)) {
                if (BALANCE.containsMatchIn(s.substring(0, m.range.first))) continue
                if (AFTER_PROMO_AMOUNT.containsMatchIn(s.substring(m.range.last + 1))) continue

                val symbol = m.groupValues[1].ifEmpty { m.groupValues[4] }
                val minor = toMinor(m.groupValues[2].ifEmpty { m.groupValues[3] }) ?: continue
                val merchant = merchant(s)
                    ?: merchant(cleanTitle)
                    ?: titleAsMerchant(cleanTitle, isCardTap)
                return ParsedExpense(minor, iso(symbol), merchant)
            }
        }
        return null
    }

    /** The last separator is the decimal point only when one or two digits follow it. */
    private fun toMinor(raw: String): Long? {
        val cut = raw.lastIndexOfAny(charArrayOf('.', ','))
        val decimals = if (cut >= 0 && raw.length - cut - 1 <= 2) raw.substring(cut + 1) else ""
        val whole = (if (decimals.isEmpty()) raw else raw.substring(0, cut)).filter(Char::isDigit)
        if (whole.isEmpty() || whole.length > 10) return null
        val wholeLong = whole.toLongOrNull() ?: return null
        val decLong = decimals.padEnd(2, '0').toLongOrNull() ?: return null
        val minor = wholeLong * 100 + decLong
        return minor.takeIf { it > 0 }
    }

    private fun iso(symbol: String) = when (symbol.uppercase().removeSuffix(".")) {
        "RM", "MYR" -> "MYR"
        "SGD", "SG$", "S$" -> "SGD"
        "USD", "US$" -> "USD"
        "AUD", "AU$", "A$" -> "AUD"
        "CAD", "CA$", "C$" -> "CAD"
        "NZD", "NZ$" -> "NZD"
        "HKD", "HK$" -> "HKD"
        "TWD", "NT$" -> "TWD"
        "BRL", "R$" -> "BRL"
        "IDR", "RP" -> "IDR"
        "EUR", "€" -> "EUR"
        "GBP", "£" -> "GBP"
        "INR", "₹", "RS" -> "INR"
        "JPY", "¥" -> "JPY"
        "CNY" -> "CNY"
        "THB", "฿" -> "THB"
        "PHP", "₱" -> "PHP"
        "VND", "₫" -> "VND"
        "KRW", "₩" -> "KRW"
        else -> "$"
    }

    /** Account, card, and reference numbers are stripped: they must never be stored. */
    private fun merchant(sentence: String): String? = MERCHANT.findAll(sentence)
        .map { it.groupValues[1].replace(CARD_OR_REF_DIGITS, "").trim(' ', '-', ':', '.', '·', '•') }
        .firstOrNull { name ->
            name.length >= 2 &&
                name.any(Char::isLetter) &&
                (!name.first().isDigit() || NUMBERED_NAME.containsMatchIn(name)) &&
                !BAD_MERCHANT.containsMatchIn(name)
        }
        ?.take(60)

    /** For verb-less wallet alerts (e.g. Google Wallet), the title itself is often the merchant name. */
    private fun titleAsMerchant(title: String, isCardTap: Boolean): String? {
        if (!isCardTap || title.isEmpty()) return null
        if (SPEND.containsMatchIn(title) || AMOUNT.containsMatchIn(title)) return null
        val cleaned = title.replace(CARD_OR_REF_DIGITS, "").trim(' ', '-', ':', '.', '·', '•')
        return cleaned.takeIf { it.length in 2..60 && it.any(Char::isLetter) && !BAD_MERCHANT.containsMatchIn(it) }
    }
}
