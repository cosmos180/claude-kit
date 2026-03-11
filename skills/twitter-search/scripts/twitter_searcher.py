#!/usr/bin/env python3
"""
Twitter/X Topic Searcher
Search for latest discussions on X/Twitter using free/public data sources.
"""

import re
import json
import argparse
from datetime import datetime, timedelta
from typing import List, Dict, Optional
import sys

try:
    import requests
    from bs4 import BeautifulSoup
    import html
except ImportError:
    print("Required packages missing. Install with: pip install requests beautifulsoup4", file=sys.stderr)
    sys.exit(1)


class TwitterSearcher:
    """Search Twitter/X using Nitter instances and public endpoints."""

    # List of public Nitter instances (open-source Twitter frontends)
    NITTER_INSTANCES = [
        "nitter.poast.org",
        "nitter.privacydev.net",
        "nitter.net",
        "nitter.fdn.fr",
        "nitter.1d4.us",
    ]

    def __init__(self, timeout: int = 10):
        self.timeout = timeout
        self.session = requests.Session()
        self.session.headers.update({
            'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'
        })

    def search(
        self,
        query: str,
        time_range: str = "today",
        limit: int = 20,
        language: Optional[str] = None
    ) -> List[Dict]:
        """
        Search Twitter for the given query.

        Args:
            query: Search keyword or hashtag
            time_range: "today" or "this_week"
            limit: Maximum number of results
            language: Language code filter (e.g., "en", "zh")

        Returns:
            List of tweet dictionaries
        """
        results = []

        # Build search query with filters
        search_query = self._build_search_query(query, time_range, language)

        # Try direct Nitter search first
        for instance in self.NITTER_INSTANCES:
            try:
                url = f"https://{instance}/search"
                params = {
                    "q": search_query,
                    "f": "tweets",
                    "e": "tweets"
                }

                response = self.session.get(url, params=params, timeout=self.timeout)

                if response.status_code == 200:
                    tweets = self._parse_nitter_results(response.text, instance)
                    if tweets:
                        results.extend(tweets)
                        break
                elif response.status_code == 429:
                    continue
            except Exception:
                continue

        # If no results from Nitter search, try user search
        if not results:
            for instance in self.NITTER_INSTANCES:
                try:
                    # Try searching with a different URL pattern
                    url = f"https://{instance}/search"
                    params = {"q": query, "type": "tweets"}

                    response = self.session.get(url, params=params, timeout=self.timeout)

                    if response.status_code == 200:
                        tweets = self._parse_nitter_results_alt(response.text, instance)
                        if tweets:
                            results.extend(tweets)
                            break
                except Exception:
                    continue

        # Remove duplicates and limit results
        seen_ids = set()
        unique_results = []
        for tweet in results:
            tweet_id = tweet.get('id')
            if tweet_id and tweet_id not in seen_ids:
                seen_ids.add(tweet_id)
                unique_results.append(tweet)
            elif tweet.get('text') and tweet['text'] not in [t.get('text') for t in unique_results]:
                unique_results.append(tweet)

        return unique_results[:limit]

    def _build_search_query(self, query: str, time_range: str, language: Optional[str]) -> str:
        """Build search query with filters."""
        parts = [query]

        # Add time filter
        if time_range == "today":
            # Today's tweets
            today = datetime.now().strftime("%Y-%m-%d")
            parts.append(f"since:{today}")
        elif time_range == "this_week":
            # This week
            week_ago = (datetime.now() - timedelta(days=7)).strftime("%Y-%m-%d")
            parts.append(f"since:{week_ago}")

        # Add language filter
        if language:
            parts.append(f"lang:{language}")

        return " ".join(parts)

    def _parse_nitter_results(self, html_content: str, instance: str) -> List[Dict]:
        """Parse tweets from Nitter HTML response."""
        tweets = []
        soup = BeautifulSoup(html_content, 'html.parser')

        # Find tweet containers - try multiple class patterns
        timeline = soup.find('div', class_='timeline')
        if not timeline:
            timeline = soup.find('div', class_='timeline-container')
        if not timeline:
            main_content = soup.find('main')
            if main_content:
                timeline = main_content

        if not timeline:
            return tweets

        # Try different class patterns for tweets
        tweet_elements = timeline.find_all('div', class_='timeline-item')
        if not tweet_elements:
            tweet_elements = timeline.find_all('div', class_='tweet')
        if not tweet_elements:
            tweet_elements = timeline.find_all('article', class_='tweet-card')

        for tweet_elem in tweet_elements:
            try:
                tweet = self._extract_tweet_data(tweet_elem, instance)
                if tweet:
                    tweets.append(tweet)
            except Exception:
                continue

        return tweets

    def _parse_nitter_results_alt(self, html_content: str, instance: str) -> List[Dict]:
        """Alternative parser for different Nitter HTML structure."""
        tweets = []
        soup = BeautifulSoup(html_content, 'html.parser')

        # Look for any element that might be a tweet
        for elem in soup.find_all(['div', 'article'], class_=lambda x: x and ('tweet' in x.lower() or 'status' in x.lower())):
            try:
                tweet = self._extract_tweet_data_alt(elem, instance)
                if tweet:
                    tweets.append(tweet)
            except Exception:
                continue

        return tweets

    def _extract_tweet_data(self, elem, instance: str) -> Optional[Dict]:
        """Extract data from a single tweet element."""
        # Tweet text
        tweet_content = elem.find('div', class_='tweet-content')
        if not tweet_content:
            return None

        text = html.unescape(tweet_content.get_text(strip=True))

        # Author info
        author_elem = elem.find('a', class_='username')
        author = author_elem.get_text(strip=True).lstrip('@') if author_elem else "unknown"

        display_name_elem = elem.find('a', class_='fullname')
        display_name = display_name_elem.get_text(strip=True) if display_name_elem else author

        # Tweet ID and link
        tweet_link = elem.find('a', class_='tweet-link')
        if tweet_link:
            href = tweet_link.get('href', '')
            # Extract ID from path like /user/status/123456789
            match = re.search(r'/status/(\d+)', href)
            tweet_id = match.group(1) if match else None
            full_url = f"https://{instance}{href}" if href.startswith('/') else href
        else:
            tweet_id = None
            full_url = None

        # Timestamp
        time_elem = elem.find('span', class_='tweet-date')
        timestamp = time_elem.get('title') if time_elem else None

        # Engagement metrics
        stats = {}
        for stat_type in ['comments', 'retweets', 'likes']:
            stat_elem = elem.find('span', class_=f'icon-container-{stat_type}')
            if stat_elem:
                stat_text = stat_elem.get_text(strip=True)
                stats[stat_type] = stat_text if stat_text else "0"

        return {
            'id': tweet_id,
            'text': text,
            'author': author,
            'display_name': display_name,
            'url': full_url or f"https://twitter.com/{author}/status/{tweet_id}" if tweet_id else None,
            'timestamp': timestamp,
            'stats': stats,
            'source': 'nitter'
        }

    def _extract_tweet_data_alt(self, elem, instance: str) -> Optional[Dict]:
        """Alternative extraction method for different HTML structures."""
        # Try to find text content
        text = None
        for text_class in ['tweet-content', 'tweet-text', 'content', 'text']:
            text_elem = elem.find(['p', 'div', 'span'], class_=text_class)
            if text_elem:
                text = html.unescape(text_elem.get_text(strip=True))
                break

        if not text:
            return None

        # Try to find author
        author = "unknown"
        for author_class in ['username', 'user-handle', 'handle']:
            author_elem = elem.find(['a', 'span'], class_=author_class)
            if author_elem:
                author = author_elem.get_text(strip=True).lstrip('@')
                break

        # Try to find tweet link
        tweet_id = None
        full_url = None
        for link in elem.find_all('a', href=True):
            href = link['href']
            if '/status/' in href:
                match = re.search(r'/status/(\d+)', href)
                if match:
                    tweet_id = match.group(1)
                    if href.startswith('http'):
                        full_url = href
                    else:
                        full_url = f"https://twitter.com{href}"
                break

        return {
            'id': tweet_id,
            'text': text,
            'author': author,
            'display_name': author,
            'url': full_url,
            'timestamp': None,
            'stats': {},
            'source': 'nitter-alt'
        }

    def format_results(self, tweets: List[Dict]) -> str:
        """Format search results for display."""
        if not tweets:
            return "No tweets found. Try a different search term or time range."

        output = []
        output.append(f"📱 Found {len(tweets)} tweets:\n")

        for i, tweet in enumerate(tweets, 1):
            output.append(f"--- Tweet {i} ---")
            output.append(f"👤 @{tweet['author']} ({tweet['display_name']})")
            output.append(f"💬 {tweet['text'][:200]}{'...' if len(tweet['text']) > 200 else ''}")

            if tweet.get('stats'):
                stats_str = ", ".join(f"{k}: {v}" for k, v in tweet['stats'].items() if v != '0')
                if stats_str:
                    output.append(f"📊 {stats_str}")

            if tweet.get('url'):
                output.append(f"🔗 {tweet['url']}")

            if tweet.get('timestamp'):
                output.append(f"🕐 {tweet['timestamp']}")

            output.append("")

        return "\n".join(output)

    def format_json(self, tweets: List[Dict]) -> str:
        """Format results as JSON."""
        return json.dumps(tweets, ensure_ascii=False, indent=2)


def main():
    parser = argparse.ArgumentParser(description="Search X/Twitter for latest discussions")
    parser.add_argument("query", help="Search keyword or hashtag")
    parser.add_argument("-t", "--time", choices=["today", "this_week"], default="today",
                       help="Time range (default: today)")
    parser.add_argument("-l", "--limit", type=int, default=20,
                       help="Maximum number of results (default: 20)")
    parser.add_argument("--lang", help="Filter by language code (e.g., en, zh)")
    parser.add_argument("-j", "--json", action="store_true",
                       help="Output as JSON")
    parser.add_argument("-o", "--output", help="Save to file")

    args = parser.parse_args()

    searcher = TwitterSearcher()

    print(f"🔍 Searching X/Twitter for: {args.query}")
    print(f"⏰ Time range: {args.time}")
    print(f"📊 Limit: {args.limit} results\n")

    tweets = searcher.search(
        query=args.query,
        time_range=args.time,
        limit=args.limit,
        language=args.lang
    )

    if args.json:
        output = searcher.format_json(tweets)
    else:
        output = searcher.format_results(tweets)

    if args.output:
        with open(args.output, 'w', encoding='utf-8') as f:
            f.write(output)
        print(f"✅ Results saved to: {args.output}")
    else:
        print(output)


if __name__ == "__main__":
    main()
