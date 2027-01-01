# U SOLUTION কেন্দ্রীয় ডাটাবেজ — সেটআপ নির্দেশিকা

## এই ধাপে কী তৈরি হয়েছে
- কেন্দ্রীয় তথ্য সংরক্ষণের PostgreSQL টেবিল
- প্রকাশিত তথ্য সবার জন্য পড়ার নীতি
- শুধু অনুমোদিত অ্যাডমিনের জন্য যোগ/সম্পাদনা/মুছে ফেলার নীতি (RLS)
- খসড়া, প্রকাশিত ও আর্কাইভ—তিনটি অবস্থা
- সার্চের জন্য ইনডেক্স

## এখনো কী চালু হয়নি
এই ফাইলগুলো GitHub-এ যোগ হলেই অনলাইন ডাটাবেজ তৈরি হয় না। Supabase-এ একটি প্রকল্প তৈরি, SQL চালানো, অ্যাডমিন অ্যাকাউন্ট অনুমোদন এবং ওয়েবসাইটে Project URL ও publishable/anon key যুক্ত করা বাকি। এগুলো না হওয়া পর্যন্ত বর্তমান ওয়েবসাইট আগের মতোই চলবে; কেন্দ্রীয় ডাটাবেজে তথ্য সংরক্ষণ করবে না।

## ধাপে ধাপে চালু করার নিয়ম
1. https://supabase.com/ এ নিজের অ্যাকাউন্টে সাইন ইন করে New project তৈরি করুন।
2. প্রকল্পের Database → SQL Editor খুলুন।
3. এই রিপোজিটরির `database/supabase-schema.sql` ফাইলের সম্পূর্ণ SQL কপি করে SQL Editor-এ চালান।
4. Authentication → Users থেকে নিজের ইমেইল দিয়ে একটি user তৈরি করুন এবং ইমেইল যাচাই করুন।
5. Authentication → Users-এ নিজের user-এর UUID কপি করুন।
6. SQL Editor-এ নিচের কমান্ড চালান; UUID-এর জায়গায় নিজের UUID বসাবেন:

```sql
insert into public.admin_profiles (user_id, role)
values ('আপনার-USER-UUID', 'admin')
on conflict (user_id) do nothing;
```

7. Project Settings → API থেকে Project URL এবং publishable key (পুরোনো প্রকল্পে anon public key) নিন। এগুলো ওয়েবসাইটের browser client-এ ব্যবহার করা যায়; এগুলোকে গোপন service key ভেবে বিভ্রান্ত হবেন না।
8. **service_role / secret key কখনো HTML, JavaScript, GitHub repository বা কাউকে পাঠাবেন না।** এটি RLS এড়িয়ে যেতে পারে।
9. এরপর ওয়েবসাইটে নিরাপদ কনফিগারেশন, অ্যাডমিন লগইন ও সার্চ সংযোগের পরের ধাপ সম্পন্ন করতে হবে।

## নিরাপত্তা
- এই SQL-এ RLS চালু আছে।
- সাধারণ দর্শক শুধু `published` তথ্য পড়তে পারে।
- অ্যাডমিন হিসেবে তালিকাভুক্ত Auth ব্যবহারকারী খসড়া/প্রকাশিত তথ্য পরিচালনা করতে পারে।
- প্রথম অ্যাডমিন যোগ করার UUID নিশ্চিত না হওয়া পর্যন্ত কাউকে admin করবেন না।
- নিয়মিত Supabase backup/export রাখুন। GitHub-এ কোনো password, secret key বা ব্যক্তিগত তথ্য commit করবেন না।

## বর্তমান অবস্থা
**প্রস্তুত:** ডাটাবেজের কাঠামো ও প্রবেশাধিকার নীতির SQL ফাইল।

**পরবর্তী প্রয়োজন:** Supabase প্রকল্প তৈরি ও SQL চালানো; তারপর public search এবং admin dashboard-কে live database-এর সঙ্গে সংযুক্ত করা।
