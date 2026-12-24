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
    fun skipsBalancesAndKeepsTheSpentAmount() {
        assertEquals(1000L, p("Balance RM90.00. You paid RM10.00 to A")?.amountMinor)
        assertEquals(1000L, p("You paid RM10.00 to A. Available balance RM90.00")?.amountMinor)
        assertEquals(1000L, p("You paid RM10.00 to A. You earned 10 reward points.")?.amountMinor)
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
            "RM30.00 refund for your purchase",
            "You received RM100.00 payment from Ali",
            "Ali paid you RM15.00",
            "Payment of RM15.00 from Ali to your account",
            "Reload of RM50.00: payment successful",
            "Your payment of RM80.00 is due on 5 Jan",
            "RM99.00 will be charged tomorrow",
            "Ali requested a payment of RM12.00",
            "Get up to RM10 cashback on your next payment",
            "Payment RM0.00",
            "Your balance is RM500.00",
            "Lunch for RM12?",
            "Payment successful",
        )) assertNull(text, p(text))
        assertNull("Bill Reminder", p("Payment of RM49.90 to Spotify", "Bill Reminder"))
        assertNull("Payment Request", p("Payment of RM25.00 to Alice", "Payment Request"))
    }
}
