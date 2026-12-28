# VoSci Pitch SDK licence

Version 3, December 28, 2026

This is an agreement between you (the company or person using the SDK) and Manuel Music Studio, LLC, which operates VoSci ("VoSci"). By installing or using the VoSci Pitch SDK (the "SDK") you accept it. If you accept for a company, you confirm that you may do so.

## 1. What you may do

VoSci gives you a non-exclusive, non-transferable licence, for as long as you keep to this agreement, to:

- use the SDK to develop and test your apps and websites;
- include the SDK in the apps and on the domains named in your licence key, and give those apps to your users in any number, without royalties;
- change the wrapper source code (the Swift, Kotlin, C# and TypeScript files) for use in your apps.

VoSci keeps all other rights. The SDK is licensed, not sold.

## 2. Which licence you need

| Licence | Who it is for | Price | Credit to VoSci |
|---|---|---|---|
| Evaluation | Development and testing only: without a key on `localhost`, in the iOS Simulator and in debug builds that use the Android package; anywhere else with a 30-day key | Free | None |
| Community | Companies and people with under US$100,000 in yearly gross revenue or funding | Free | Required (section 3) |
| Commercial | Under US$2 million in yearly gross revenue or funding, for up to 10 domains and 10 apps | US$3,000 a year | None |
| Enterprise | US$2 million or more, or more domains or apps, or custom terms | By contract | None |

Revenue and funding are those of your whole company group over the last 12 months. You confirm the right licence when you get a key and each time you renew. If you outgrow yours, move to the right one within 30 days. If VoSci has good reason to doubt which one you need, it may ask you, at most once a year, for reasonable proof, and will keep that confidential.

A Commercial licence includes US$3,000 of VoSci API credit, which is used under the API terms, expires after 12 months, and does not combine with other bonus credit.

## 3. Credit under the Community licence

Show a visible "Powered by VoSci" credit that links to https://voicescience.org where your users can find it: on a public page of your website, or on an About, Credits or Settings screen of your app. You may use our badge or plain text, and you may mark a web link `nofollow` or `sponsored` if you wish. Commercial and Enterprise licences need no credit, for the SDK or for the VoSci API.

## 4. What you may not do

You may not:

- sell, share or publish the SDK by itself, or offer it to others as part of another SDK, plugin, developer tool or competing API;
- remove, change or get around the licence check, or use a key for apps or domains it does not name;
- reverse engineer, decompile or disassemble the compiled parts, except where the law allows it regardless of this agreement;
- remove copyright or licence notices.

A key inside a released app can be read by others. That is expected, and is not sharing it.

## 5. Without a valid key

Outside development builds, the SDK gives no pitch without a valid key. After a key's end date it keeps working for a time so that a late renewal does not break your app: 30 days for Community and 365 days for Commercial and Enterprise. This is not extra licence time.

## 6. Audio and data

The SDK works on the device. It never sends audio or pitch to VoSci.

With an Evaluation or Community key, or no valid key, the web, Swift and Kotlin packages send VoSci one message when they start: the domain or app ID, the SDK version, the licence type and the platform. It holds nothing about your users. Nothing is sent with a Commercial or Enterprise key, on `localhost`, in the iOS Simulator or in debug builds that use the Android package. The desktop and Unity libraries never send it.

You are responsible for your own app: its privacy notices, asking for the microphone, and consent, including a parent's where the law asks for it.

## 7. Measurements only

The SDK measures pitch. It is not a medical device, and does not diagnose or treat anything. You may use it in products for speech or voice therapy, but you alone are responsible for their approval, validation, claims and warnings. You may not describe VoSci or the SDK as clinical-grade, or as cleared or approved by the FDA or any other regulator.

## 8. Payment

Commercial fees are paid yearly in advance and are not refundable, except where the law requires it. If a payment is refunded, disputed or reversed, VoSci may end the licence and remove the unused API credit that came with it.

## 9. Updates and support

VoSci may release new versions but does not have to. You may go on using a version you already have while your licence lasts. Support is by email at support@voicescience.org, without a promised response time unless your contract gives one.

## 10. Ending

You may stop at any time. VoSci may end this agreement if you break it and do not put that right within 30 days of being told. It may end at once if you break section 4. When it ends, stop including the SDK in new releases, and take it out of your apps and websites within 30 days. Sections 4, 7 and 11 to 15 stay in force.

## 11. No warranty

The SDK is provided "as is" and "as available", without warranties of any kind, express or implied, including merchantability, fitness for a particular purpose, accuracy and non-infringement, as far as the law allows.

## 12. Limit of liability

As far as the law allows, VoSci is not liable for indirect, incidental, special, consequential or punitive damages, or for lost profits, revenue or data. VoSci's total liability for everything arising from the SDK or this agreement is limited to the greater of US$100 and what you paid VoSci for the SDK in the 12 months before the claim.

## 13. Claims about your product

If someone makes a claim against VoSci because of your app, how you use the SDK, or your breach of this agreement, you will cover VoSci's resulting costs and damages, except where VoSci caused the claim. VoSci will tell you promptly and let you run the defence.

## 14. Disputes

Colorado law governs this agreement, without regard to its conflict of law rules. Write to the other side first and allow 30 days to settle the matter. After that, disputes go to binding arbitration in Colorado under the rules of the American Arbitration Association, one party against the other and not as a class. Either side may instead use a small claims court, or ask a court to stop misuse of its intellectual property.

## 15. General

You may not use or export the SDK where United States export or sanctions law forbids it. You may not transfer it without VoSci's written consent, except with the sale of your business. If a part cannot be enforced, the rest stays in force. A signed contract with VoSci comes before this text where they differ. VoSci may change this text for later versions of the SDK; the version you installed keeps the text it came with.

The SDK includes open-source software under its own licences, listed in `THIRD_PARTY_NOTICES.md`.
