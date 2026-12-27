package com.coinpath.app.capture

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class ExpenseParserTest {
    private fun p(body: String, title: String = "") = ExpenseParser.parse(title, body)

    @Test
    fun readsPaymentsAcrossWordingsAndCurrencies() {
        assertEquals(ParsedExpense(1250, "MYR", "Kedai Ali"), p("You paid RM12.50 to Kedai Ali using your eWallet."))
        assertEquals(ParsedExpense(123450, "MYR", "AEON BIG"), p("RM 1,234.50 spent at AEON BIG on 12/12."))
        assertEquals(ParsedExpense(800, "MYR", "Grab"), p("Amount: RM8.00 to Grab", "Payment successful"))
        assertEquals(ParsedExpense(500, "MYR", "Warung Siti"), p("Pembayaran RM5.00 kepada Warung Siti berjaya."))
        assertEquals(ParsedExpense(2500000, "IDR", "Toko Maju"), p("Payment of Rp25.000 to Toko Maju"))
        assertEquals(ParsedExpense(1990, "EUR", "Cafe"), p("Card purchase 19,90 EUR at Cafe"))
        assertEquals(ParsedExpense(50000, "INR", "Store"), p("Rs. 500 debited for payment at Store"))
        assertEquals(ParsedExpense(450, "$", "Deli"), p("You spent $4.50 at Deli"))
    }

    @Test
    fun readsMalaysianBanksEwalletsAndCardTapAlerts() {
        // Maybank2u Scan & Pay
        assertEquals(
            ParsedExpense(650, "MYR", "HIDUP CERGAS UNIMAP"),
            ExpenseParser.parse(
                "Maybank2u: Scan & Pay",
                "Successful payment of RM 6.50 to HIDUP CERGAS UNIMAP. REF: 175211920Q.",
            ),
        )
        assertEquals(
            ParsedExpense(400, "MYR", "AFWAN TEGUH ENTERPRISE"),
            p("You've transferred RM 4.00 to AFWAN TEGUH ENTERPRISE. REF: 921467929Q.", "Maybank2u: Scan & Pay"),
        )
        // DuitNow Transfer / QR
        assertEquals(
            ParsedExpense(5000, "MYR", "AHMAD BIN ALI"),
            p("DuitNow Transfer of RM50.00 to AHMAD BIN ALI is successful."),
        )
        assertEquals(
            ParsedExpense(950, "MYR", "RESTORAN NASI KANDAR"),
            p("RM 9.50 transferred to RESTORAN NASI KANDAR.", "DuitNow QR"),
        )
        assertEquals(
            ParsedExpense(950, "MYR", "Kedai Ali"),
            p("DuitNow QR: RM 9.50 to Kedai Ali"),
        )
        // Malay bank debit / transfer
        assertEquals(
            ParsedExpense(1800, "MYR", "SPEEDMART 99"),
            p("RM 18.00 telah ditolak daripada akaun anda di SPEEDMART 99.", "Transaksi Berjaya"),
        )
        assertEquals(
            ParsedExpense(3000, "MYR", "KEDAI BUKU"),
            p("Pemindahan RM30.00 ke KEDAI BUKU berjaya."),
        )
        // Card ending / debit alert
        assertEquals(
            ParsedExpense(8990, "MYR", "UNIQLO MY"),
            p("Card ending 1234 used for RM89.90 at UNIQLO MY.", "Maybank2u"),
        )
        // Google Wallet verb-less tap-to-pay
        assertEquals(
            ParsedExpense(1550, "MYR", "Starbucks"),
            p("RM 15.50 · Visa •••• 1234", "Starbucks"),
        )
        assertEquals(
            ParsedExpense(1550, "MYR", "Starbucks"),
            p("RM\u00A015.50 · Visa •••• 1234", "Starbucks"),
        )
        // Real receipts that mention SST % or vouchers or reward points in the same sentence
        assertEquals(
            ParsedExpense(1420, "MYR", "GrabFood"),
            p("You paid RM14.20 to GrabFood (incl. 6% SST)."),
        )
        assertEquals(
            ParsedExpense(1200, "MYR", "Tealive"),
            p("You paid RM12.00 to Tealive with RM2.00 voucher."),
        )
        assertEquals(
            ParsedExpense(1000, "MYR", "Kedai Kopi"),
            p("You paid RM10.00 to Kedai Kopi and earned 10 reward points."),
        )
        // Non-breaking space between RM and amount
        assertEquals(
            ParsedExpense(750, "MYR", "ZUS Coffee"),
            p("You paid RM\u00A07.50 at ZUS Coffee."),
        )
    }

    @Test
    fun keepsMerchantNamesThatStartLikeAReference() {
        for (name in listOf("Refresh Cafe", "Reflex Gym", "Reference Books")) {
            assertEquals(name, p("You paid RM10.00 to $name.")?.merchant)
        }
        assertEquals("Kedai Ali", p("You paid RM10.00 to Kedai Ali Ref: AB12.")?.merchant)
    }

    @Test
    fun readsStatementSettlementsAndCardUseAlerts() {
        assertEquals(20000L, p("You've paid RM200.00 for your credit card statement.")?.amountMinor)
        assertEquals(1200L, p("You paid RM12.00 to Kedai Ali.", "e-Statement")?.amountMinor)
        assertEquals(5000L, p("Your card ending 1234 has been used for RM50.00 at AEON.")?.amountMinor)
        assertEquals(5000L, p("Card ending **1234 was used at AEON for RM50.00.")?.amountMinor)
        assertEquals(950L, p("RM 9.50 to Kedai Ali", "DuitNow QR")?.amountMinor)
    }

    @Test
    fun skipsBalancesAndKeepsTheSpentAmount() {
        assertEquals(1000L, p("Balance RM90.00. You paid RM10.00 to A")?.amountMinor)
        assertEquals(1000L, p("You paid RM10.00 to A. Available balance RM90.00")?.amountMinor)
        assertEquals(1000L, p("You paid RM10.00 to A. You earned 10 reward points.")?.amountMinor)
    }

    @Test
    fun keepsShopNamesThatLookLikePromosNumbersOrAbbreviations() {
        for (name in listOf("Win Win Mart", "Deal Mart", "Offer Store", "99 Speedmart", "99 MART", "3 Decor", "7-Eleven")) {
            assertEquals(name, p("You paid RM10.00 to $name.")?.merchant)
        }
        assertEquals("Ali & Sons Sdn. Bhd", p("You paid RM10.00 to Ali & Sons Sdn. Bhd.")?.merchant)
        assertEquals("ABC SDN. BHD", p("You paid RM10.00 to ABC SDN. BHD.")?.merchant)
        assertEquals("Kedai Ali", p("You paid RM10 to Kedai Ali at 3:45 PM")?.merchant)
        assertEquals("SHELL JITRA", p("Debit Card: RM45.00 at SHELL JITRA approved")?.merchant)
        assertEquals("Ali", p("Anda telah membayar RM8.00 kepada Ali")?.merchant)
    }

    @Test
    fun ignoresUnfinishedAndIncomingMoney() {
        for (text in listOf(
            "Your salary of RM3000.00 has been transferred into your bank",
            "Your auto-pay of RM50.00 has been set up",
            "Purchase insurance from only RM1.00 a day",
            "Make a payment of RM100.00 before 5 Jan to avoid late charges",
            "Your payment of RM80.00 to TNB is pending",
            "Transaction of RM80.00 could not be completed",
            "Pembayaran RM20.00 belum berjaya",
            "You've been paid RM50.00",
            "Withdrawal of RM50.00 from GO+ to eWallet",
            "Bil TNB anda RM120.00 perlu dibayar",
            "Your bill of RM120.00 has not been paid",
            "Offer: purchase travel insurance for RM9.90 today!",
            "Win RM5000 when you've paid with QR!",
        )) assertNull(text, p(text))
    }

    @Test
    fun neverStoresCardOrAccountNumbers() {
        assertEquals("Ali", p("RM5.00 transferred to Ali 1234567890")?.merchant)
    }

    @Test
    fun ignoresEverythingThatIsNotACompletedPayment() {
        for (text in listOf(
            "Your OTP for payment of RM50.00 is 123456",
            "TAC 998877 for transaction RM10.00. Do not share",
            "Payment of RM50.00 declined",
            "Transaksi RM20.00 tidak berjaya",
            "Transaksi RM20.00 ditolak",
            "RM30.00 refund for your purchase",
            "You received RM100.00 payment from Ali",
            "Ali paid you RM15.00",
            "Ali transferred RM50.00 to your account",
            "RM20.00 transferred to you from Ali",
            "Payment of RM15.00 from Ali to your account",
            "Reload of RM50.00: payment successful",
            "Your payment of RM80.00 is due on 5 Jan",
            "RM99.00 will be charged tomorrow",
            "Ali requested a payment of RM12.00",
            "Get up to RM10 cashback on your next payment",
            "Win RM500 voucher today!",
            "Enjoy 20% off your next RM30 order",
            "Flash sale! Phones from RM99. Ref: SALE2026",
            "Your Visa card limit has been increased to RM 8,000.",
            "DuitNow transfer RM50.00 from Ali has arrived.",
            "Bayar bil anda sekarang RM99.00",
            "Your card ending 1234 statement is ready. Total amount RM500.00",
            "Your card ending 1234 statement of RM500.00 is ready.",
            "DuitNow QR: RM 9.50 from Ali",
            "Get your DuitNow QR today for only RM10.00",
            "Payment RM0.00",
            "Your balance is RM500.00",
            "Lunch for RM12?",
            "Payment successful",
        )) assertNull(text, p(text))
        assertNull("Bill Reminder", p("Payment of RM49.90 to Spotify", "Bill Reminder"))
        assertNull("Payment Request", p("Payment of RM25.00 to Alice", "Payment Request"))
    }

    @Test
    fun supportsIndonesianRpDotAndSpaceGroupedThousands() {
        assertEquals(
            ParsedExpense(2500000, "IDR", "Toko Maju"),
            p("Pembayaran Rp. 25.000 kepada Toko Maju"),
        )
        assertEquals(
            ParsedExpense(125050, "EUR", "Bakery"),
            p("You paid €1 250,50 at Bakery."),
        )
    }

    @Test
    fun rejectsPushApprovalsMultiLineIncomingBalancesAndRefIds() {
        // Imperative 2FA / approval prompts
        assertNull(p("Approve payment of RM 450.00 to SHOPEE"))
        assertNull(p("Please authorise transaction of RM 120.00 at LAZADA"))
        assertNull(p("Sahkan pembayaran RM 90.00 kepada TNB"))
        // Past-tense approved stays accepted
        assertEquals("SHELL JITRA", p("Debit Card: RM45.00 at SHELL JITRA approved")?.merchant)

        // Multi-line incoming transfer / reload / refund bypasses
        assertNull(p("You have received a transfer from Ali.\nAmount: RM 500.00", "Transaction Successful"))
        assertNull(p("Received from Ali", "Payment of RM 100.00"))
        assertNull(p("You paid RM 50.00? No: +RM 50.00 credited"))
        assertNull(p("Bayaran balik RM 40.00 kepada akaun anda"))
        assertNull(p("Pembayaran RM 25.00 dipulangkan"))
        // Credit prefix
        assertNull(p("Transaction +RM 50.00"))

        // Balance guard with digits or >20 chars
        assertNull(p("Baki akaun 1234 anda ialah RM 4,500.00"))
        assertNull(p("Debit card balance as of 15/03 is RM 4,500.00"))

        // Reference IDs and 3-decimal leading zero
        assertEquals(ParsedExpense(1500, "MYR", null), p("Order #RM202604A: You paid RM 15.00"))
        assertEquals(ParsedExpense(1500, "MYR", null), p("Paid ref TXN12345MYR for 15.00 MYR"))
        assertEquals(ParsedExpense(1, "USD", null), p("You paid USD 0.005"))
    }
}
