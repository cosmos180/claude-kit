#!/usr/bin/env python3
"""
Simple wrapper for Twitter search with easy-to-use interface.
"""

import sys
import os

# Add the scripts directory to path
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from twitter_searcher import TwitterSearcher


def quick_search(query: str, time_range: str = "today", limit: int = 20) -> str:
    """
    Quick search function for easy integration.

    Args:
        query: Search term or hashtag
        time_range: "today" or "this_week"
        limit: Number of results

    Returns:
        Formatted search results
    """
    searcher = TwitterSearcher()
    tweets = searcher.search(query=query, time_range=time_range, limit=limit)
    return searcher.format_results(tweets)


if __name__ == "__main__":
    # Simple command line interface
    if len(sys.argv) < 2:
        print("Usage: python search_wrapper.py <query> [today|this_week] [limit]")
        sys.exit(1)

    query = sys.argv[1]
    time_range = sys.argv[2] if len(sys.argv) > 2 else "today"
    limit = int(sys.argv[3]) if len(sys.argv) > 3 else 20

    print(quick_search(query, time_range, limit))
