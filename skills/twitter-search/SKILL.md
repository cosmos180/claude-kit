---
name: twitter-search
description: Search X/Twitter for latest discussions on specific topics within time ranges (today, this week). Use when users want to find trending discussions, track real-time conversations, monitor topic trends, or discover what people are saying about a specific subject on X/Twitter.
---

# Twitter/X Topic Search

Search for the latest discussions and trending topics on X (formerly Twitter).

## When to Use This Skill

Use this skill when the user wants to:
- Find the latest discussions about a specific topic on X/Twitter
- Track real-time trending conversations
- Monitor what people are saying about a product, brand, or event
- Discover popular opinions and discussions from today or this week
- Research social media sentiment around a topic

## How It Works

This skill searches X/Twitter using multiple data sources:
1. **Nitter instances** - Open-source Twitter frontends (no API key required)
2. **Public search endpoints** - When available
3. **Configurable API support** - Optionally use Twitter API if user provides credentials

## Parameters

- **topic** (required): The search keyword or hashtag to search for
- **time_range** (optional): Time filter - "today" or "this_week" (default: "today")
- **limit** (optional): Number of results to return (default: 20)
- **language** (optional): Filter by language code, e.g., "en", "zh" (default: all)

## Output Format

Returns structured data including:
- Tweet text and author
- Timestamp and engagement metrics
- Direct links to original tweets
- Trending hashtags and mentions

## Examples

```
"Search for discussions about #AI today"
"Find latest tweets about Claude this week"
"What are people saying about Bitcoin today?"
```
