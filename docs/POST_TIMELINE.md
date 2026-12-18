# LinkedIn post timeline — FunnelIQ

The post line from the pitch deck (slide 10), with real dates and times. Drafts live in the `linkedin-posts` repo, folder `FunnelIQ/`.

**First post:** **Tue Jan 5, 2027** · **Last post:** Thu Feb 11, 2027 · **Time zone:** Eastern (ET)

**Moved on Dec 17, 2026:** the first teaser dates (Dec 15–17) passed, so the teasers now open the first full week after the holidays and everything after them moved one week later. The three teaser pictures are done (`post0a/b/c-picture.png` in `linkedin-posts/FunnelIQ/`).

## The timeline

| Post week | Date | Time (ET) | # | Post | Account | Picture |
|---|---|---|---|---|---|---|
| 1 | **Tue Jan 5** | 8:30 | 0a | Teaser: our funnel doesn't stop at "deal closed" | Samir | ✅ `post0a-picture.png`: 8,000 leads → 842 deals → ? → ? |
| 1 | **Wed Jan 6** | 8:30 | 0b | Teaser: the data before cleaning | Samriti | ✅ `post0b-picture.png`: 797 of 842 revenue values are 0, Portuguese categories |
| 1 | **Thu Jan 7** | 8:30 | 0c | Teaser: six questions we'll answer | Rebal | ✅ `post0c-picture.png`: the six questions |
| 2 | **Tue Jan 12** | 8:30 | 1 | Kickoff: the question and the data | Samir | Funnel diagram: lead → deal → first sale → revenue |
| 2 | **Thu Jan 14** | 8:30 | 2 | Cleaning a funnel across 2 datasets | Samriti | Before/after table |
| 3 | **Tue Jan 19** | 8:30 | 3 | The sellers who "never sold" | Samriti | Deals won vs orders per month, Aug 2018 cut-off marked |
| 3 | **Thu Jan 21** | 8:30 | 4 | A funnel isn't one table | Samir | Star-schema diagram |
| 4 | **Tue Jan 26** | 8:30 | 5 | Where leads drop off, and does speed matter | Rebal | Funnel bar chart with drop-off % |
| 4 | **Thu Jan 28** | 8:30 | 6 | Most deals ≠ best rep | Rebal | Rep table: deals vs activation % |
| 5 | **Wed Feb 3** | 8:30 | T | Dashboard sneak peek (QA week) | Samir, reposted by Samriti and Rebal at 12:00 | Screenshot of the Funnel Overview page |
| 6 | **Tue Feb 9** | 8:30 | 7 | Six pages, one question each | Samir | Dashboard GIF |
| 6 | **Thu Feb 11** | 8:30 / 8:45 / 9:00 | 8a–c | Final posts | Samir / Samriti / Rebal | Each person's pick |

**Count:** 13 posts on 11 days. Each account: Samir 6 (teaser, kickoff, model, sneak peek, dashboard, final), Samriti 4 (teaser, two cleaning posts, final), Rebal 4 (teaser, two analysis posts, final), plus the two reposts of the sneak peek.

### Work deadlines behind the posts

A post goes out only when its numbers are merged into `main`.

| Stage | Owner | Merged by | Needed for |
|---|---|---|---|
| Clean + control totals | Samriti | Wed Jan 13 | Posts 2–3 |
| Star schema + reconciliation | Samir | Wed Jan 20 | Post 4 |
| SQL analysis q01–q11 | Rebal | Mon Jan 25 | Posts 5–6 |
| Power BI MVP | Samir | Tue Feb 2 | Sneak peek |
| Dashboard + README findings | All | Mon Feb 8 | Posts 7–8 |

**If a stage slips, its posts move to the next Tuesday or Thursday slot.** Never post a draft with `[placeholders]` to stay on schedule.

## Why these days and times

These are common patterns from social-media timing studies and LinkedIn's own guidance on early engagement. They're a starting point, not a guarantee: check each account's analytics after the three teasers and adjust.

**Days: Tuesday, Wednesday, Thursday.** Professional audiences (recruiters, hiring managers, analysts) are most active on LinkedIn mid-week. Monday is inbox catch-up, Friday afternoon winds down, and weekends are quiet.

**Time: 8:30 ET.** Early in the workday, when people check LinkedIn before meetings. Most of our network (recruiters and analysts in Canada and the US East) is on Eastern time, so the post is fresh when they open the app.

**Nothing over the holidays; start Jan 5.** Many people are off from Dec 21 to Jan 1, so a post would reach fewer of them. The teasers open the first full week back, when people are catching up on LinkedIn, and the kickoff follows the week after.

**The teasers are one day apart (Tue / Wed / Thu), not all on one day.** Each account gets its own day, the other two can comment on it, and the project shows up in people's feeds three days running instead of once.

**One main post per account per day, at least a day between team posts.** Two of our posts on the same morning compete for the same people. The only exception is the finals, which go out 15 minutes apart on purpose so each can link to the others.

**The first hour matters most.** LinkedIn shows a post to a small group first and widens it if people react. So:

- The other two **comment** (a real sentence, not only a like) within the first hour.
- The author answers every comment on the first day.
- The repo link goes in the **first comment**, not the post (posts with outside links tend to reach fewer people).

**Every post has a picture.** Picture posts stand out in the feed. Use the pitch deck's colours (teal for the usual funnel, amber for what we add) so the series looks like one set.

## Checklist before each post

- [ ] Numbers checked against the repo (no `[placeholders]` left)
- [ ] Picture made and readable on a phone
- [ ] The other two know the time and will comment in the first hour
- [ ] Repo link ready for the first comment (the repo must be public before Jan 12)
- [ ] After posting: rename the draft to `done-…` in `linkedin-posts`
