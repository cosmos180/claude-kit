# Twitter/X Search Skill

Search for the latest discussions and trending topics on X (formerly Twitter) without requiring an API key.

## Features

- ✅ **No API Key Required** - Uses public Nitter instances
- 🔍 **Time-Based Search** - Filter by today or this week
- 🌍 **Language Support** - Filter results by language
- 📊 **Engagement Metrics** - View likes, retweets, comments
- 📄 **Multiple Formats** - Human-readable or JSON output

## Installation

Install required dependencies:

```bash
pip install requests beautifulsoup4
```

## Usage

### As a Skill

```
"Search for discussions about AI today"
"Find latest tweets about Claude this week"
"What are people saying about Bitcoin?"
```

### Command Line

```bash
# Basic search
python ~/.claude/skills/twitter-search/scripts/twitter_searcher.py "query"

# Search with time range
python ~/.claude/skills/twitter-search/scripts/twitter_searcher.py "query" --time this_week

# Search with limit
python ~/.claude/skills/twitter-search/scripts/twitter_searcher.py "query" --limit 50

# Search with language filter
python ~/.claude/skills/twitter-search/scripts/twitter_searcher.py "query" --lang en

# Output as JSON
python ~/.claude/skills/twitter-search/scripts/twitter_searcher.py "query" --json

# Save to file
python ~/.claude/skills/twitter-search/scripts/twitter_searcher.py "query" --output results.txt
```

## Search Examples

| Topic | Command |
|-------|---------|
| AI trends | `python scripts/twitter_searcher.py "#AI" --time today` |
| Claude | `python scripts/twitter_searcher.py "Claude AI" --time this_week` |
| Crypto | `python scripts/twitter_searcher.py "Bitcoin" --limit 30 --lang en` |
| Tech news | `python scripts/twitter_searcher.py "tech news OR technology" --json` |

## How It Works

This skill uses **Nitter** - open-source Twitter frontends that provide public access to Twitter content without requiring authentication. Multiple Nitter instances are tried automatically to ensure reliability.

## Notes

- Results may be delayed due to Nitter instance caching
- Some instances may be rate-limited; the script tries multiple instances automatically
- For production use, consider using the official Twitter API with your own credentials
