// Supabase details. The publishable key is safe to expose; database rules protect the data.
window.CFG = { SUPA_URL: "https://prbovtqurojmlkabeltq.supabase.co", SUPA_KEY: "sb_publishable_rSujw9YHVTShB4iCSfIsjg_1pYYsvcz", TURNSTILE_SITEKEY: "", PAY_URL: "", BANK_TEXT: "Bank transfer\nBank: First Bank Plc\nAccount name: Adeyemi Olaoluwa\nAccount number: 3036268259\n\nPayments are received by Adeyemi Olaoluwa, founder of Dchosen Digital Media Concept.\n\nAfter paying, please send your receipt to us on WhatsApp.",
  PACKAGES: [
    { name: "Silver", students: 5, price: "₦2,000", period: "per month", perks: ["Helps 5 students practise for a month", "Your name under Proudly supported by"] },
    { name: "Gold", students: 20, price: "₦8,000", period: "per month", perks: ["Helps 20 students practise for a month", "Name, logo and short message", "Link to your website or WhatsApp"] },
    { name: "Platinum", students: 50, price: "₦20,000", period: "per month", perks: ["Helps 50 students practise for a month", "Name, logo, message and link", "Thank-you shout-out on our social media"] }
  ] };
// To change a price or perk, edit the text between the quotes above. Remove a whole { ... }, line to remove a package.
// PAY_URL: optional payment link (for example a Paystack payment page) shown on the Sponsor us page. BANK_TEXT: optional bank details text shown on that page.
// TURNSTILE_SITEKEY is optional: paste a Cloudflare Turnstile site key to switch on the "I am human" check.
