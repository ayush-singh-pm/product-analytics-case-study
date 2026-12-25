# 📊 Product Analytics Case Study: Google Merchandise Store

**I acted as the PM of an online store and used SQL to find where it loses customers, then turned the findings into a prioritised plan and an A/B test.**

Data: Google's public **GA4 sample dataset** for the [Google Merchandise Store](https://shop.googlemerchandisestore.com), queried in **BigQuery** with SQL.
**4,295,584 events · 270,154 users · 92 days (1 Nov 2020 – 31 Jan 2021)** · [All SQL queries](queries.sql)

---

## The business question
> **Where does the store lose the most potential customers, and what should the team fix first?**

## Summary of findings

| # | Finding | What it means |
|---|---|---|
| 1 | Only **1.6%** of visitors buy (4,419 of 270,154) | Big room to grow at every step |
| 2 | **41% of users who add shipping details leave before payment** | The most valuable leak: these users were about to buy |
| 3 | The payment drop is **the same on desktop, mobile and tablet** (~40%) | It's not a mobile problem; something every user sees at that step |
| 4 | **94–97% of new visitors don't come back** the next week; December holiday shoppers came back about **half as often** as November visitors | Growth depends on bringing people back, not just bringing them in |
| 5 | **Paid ads** bring the visitors least likely to buy (**0.98%**), while **referral** visitors buy almost **twice** as often (**1.85%**) | Review ad targeting; consider investing in referrals and partnerships |

---

## 1. The purchase funnel
![Purchase funnel](01-funnel.png)

| Step | Users | Moved on from previous step |
|---|---|---|
| All visitors | 270,154 | |
| Viewed a product | 61,252 | 22.7% |
| Added to cart | 12,545 | 20.5% |
| Started checkout | 9,715 | 77.4% |
| Added shipping | 9,714 | ~100% |
| **Added payment** | **5,751** | **59.2%** |
| Purchased | 4,419 | 76.8% |

**Two kinds of problem:**
- **Biggest in numbers: the top of the funnel.** 77% of visitors never view a product and 80% of product viewers never add to cart. But many of them were only browsing, so they're harder to win.
- **Most valuable: the payment step.** Nearly **4,000 users** chose a product, started checkout and entered their address, then left before payment. They showed the strongest intent to buy.

**Priority:** fix the payment step first (fewer users, but each fix there turns into sales quickly), then work on product discovery as the bigger, longer-term project.

## 2. Is it a mobile problem? No.
![Payment step by device](02-payment-by-device.png)

My first guess was that the payment form was hard to use on phones. The data said otherwise: **desktop 59.2%, mobile 60.1%, tablet 61.2%** of users reach payment after adding shipping. Ruling this out saves the team from building the wrong fix. The cause is more likely something **every user sees** at that step, such as the total cost, the payment options, or trust in the checkout.

## 3. Do new users come back?
![Weekly retention](03-retention-week1.png)

| First visit | Came back 1 week later | Came back 4 weeks later |
|---|---|---|
| November weeks | 5.1–6.7% | 0.6–2.5% |
| December weeks | 2.5–3.3% | 0.5–1.0% |
| January weeks | 3.2–4.1% | not enough data yet |

- **Most visitors come once and never return.**
- **December brought the most new users** (28,545 in the week of 7 Dec), **but they returned about half as often.** A likely reason is one-time gift shopping. To confirm it, I'd compare what December and November users bought.
- **Lesson:** a spike in new visitors can look like growth, but the metric that matters is **returning users**.

## 4. Which traffic sources bring buyers?
![Buy rate by source](04-buy-rate-by-source.png)

| Source | Visitors | Buy rate |
|---|---|---|
| Referral (links from other sites) | 55,495 | **1.85%** |
| Direct | 75,951 | 1.39% |
| Organic search | 112,358 | 1.18% |
| Paid ads (cpc) | 15,528 | **0.98%** |

The store pays for its **lowest-converting** traffic. I'd review who the ads target and which pages they land on, and test more referral partnerships.

---

## Recommendations (prioritised)

| Priority | What | Why | How to measure |
|---|---|---|---|
| **1** | **Fix the payment step**, starting with the A/B test below | Highest-intent users; quick revenue impact | Shipping → payment rate (today 59.2%) |
| **2** | **Bring visitors back**: post-purchase and abandoned-cart emails, especially for holiday buyers | 94–97% never return | Week-1 and week-4 return rate |
| **3** | **Review paid ads** targeting and landing pages; test referral partnerships | Paid traffic converts lowest | Buy rate and cost per buyer by source |
| **4** | **Improve product discovery** on the homepage and product listings | 77% never view a product | Visitor → product view rate |

## A/B test plan: the payment step

| | |
|---|---|
| **Hypothesis** | Some users leave because they see the **full cost (shipping, taxes) too late**. Showing the total price earlier, in the cart, will reduce drop-off at payment. |
| **A (control)** | Current checkout |
| **B (variant)** | Cart shows the full total, including shipping, before checkout |
| **Primary metric** | Shipping → payment rate (baseline **59.2%**) |
| **Guardrail metrics** | Overall purchase rate, average order value |
| **Minimum improvement to detect** | +5 percentage points (59.2% → 64.2%) |
| **Sample size** | ~1,500 users per group (~3,000 total), at 95% confidence and 80% power |
| **Duration** | About **4 weeks** (~740 users reach the shipping step each week) |

**Trade-off:** detecting a smaller +3-point lift would need ~4,200 users per group, about **11 weeks**. I chose +5 points to get a decision in a month; if the effect is smaller, it's probably not the main cause, and we move on to the next hypothesis (payment options, trust signals).

**Note:** the data shows *where* users leave, not *why*. The cost hypothesis is unproven, which is exactly why it gets tested rather than shipped.

---

## Honest limitations
- The dataset is **obfuscated**: Google replaced some values with placeholders and says its internal consistency is somewhat limited. For example, the checkout → shipping step at ~100%, the near-identical rates across devices, and the `<Other>` / `(data deleted)` traffic sources may partly reflect this. I excluded the placeholder sources from the analysis.
- Funnel counts are **users who did each action** during the period, not a strict step-by-step sequence per session.
- The first cohort week (26 Oct) is partial (data starts 1 Nov) and was excluded; late-January cohorts don't yet have 2–4 weeks of data.
- Traffic source is the source that **first** brought each user, not every visit.
- The data is from 2020–21 and covers one store, so the findings show a **method**, not universal benchmarks.

## How I did it
1. Defined the business question before writing any query
2. Checked the data's size and time range first
3. Built the funnel, then **segmented** it (device, traffic source) to test my guesses
4. Ran a **weekly cohort retention** analysis
5. Turned the findings into prioritised recommendations and an A/B test with a sample-size calculation

**Tools:** SQL · Google BigQuery (free Sandbox) · Python (charts)

---
Built by **Ayush Singh** · [Portfolio](https://ayush-singh-pm.github.io) · [LinkedIn](https://www.linkedin.com/in/ayush-singh789) · [GitHub](https://github.com/ayush-singh-pm)
