# U SOLUTION — স্বয়ংক্রিয় তথ্য সংগ্রহ

## কী যোগ হয়েছে
- `scripts/collect_sources.py`: RSS/Atom ফিড থেকে শিরোনাম, সারাংশ, উৎসের লিংক ও তারিখ সংগ্রহ করে।
- `data/feeds.json`: অনুমোদিত উৎসের ফিড তালিকা।
- `data/inbox.json`: সংগ্রহ করা তথ্যের পর্যালোচনা-ভান্ডার।
- `.github/workflows/collect-sources.yml`: প্রতি ৬ ঘণ্টায় সংগ্রহ চালানোর GitHub Actions workflow; চাইলে Actions থেকে হাতে চালানো যায়।

## নিরাপত্তা ও প্রকাশ
সংগ্রহ করা সব রেকর্ড `pending_review` অবস্থায় থাকে। এই প্রক্রিয়া কোনো তথ্য স্বয়ংক্রিয়ভাবে প্রকাশ করে না। প্রশাসক যাচাই না করা পর্যন্ত এগুলোকে U SOLUTION-এর প্রকাশিত তথ্য হিসেবে দেখানো যাবে না। উৎসের কপিরাইট ও ব্যবহারের শর্ত মানতে হবে; RSS-এ দেওয়া সংক্ষিপ্ত সারাংশ/মেটাডেটা রাখা হয়, পূর্ণ নিবন্ধ কপি করা হয় না।

## এখনো যা করতে হবে
1. `data/feeds.json`-এ প্রকৃত সরকারি/বিশ্বস্ত RSS বা Atom feed URL বসাতে হবে। উদাহরণের URLটি placeholder, বাস্তব উৎস নয়।
2. GitHub repository Settings → Actions → General-এ workflow write permission অনুমোদিত থাকতে হবে; Actions enabled থাকতে হবে।
3. Supabase project তৈরি করে migration চালানো এবং নিরাপদ server-side credential দিয়ে review queue-কে live database-এ পাঠানোর সংযোগ আলাদা ধাপ। এখনকার সংগ্রহ GitHub repository-তে review queue রাখে; এটি Supabase-এ সংরক্ষণ করে না।
4. Front-end admin review screen এবং অনুমোদিত তথ্যের public search সংযোগ করতে হবে।

## চালানো
GitHub → Actions → “Collect U SOLUTION source updates” → Run workflow.
