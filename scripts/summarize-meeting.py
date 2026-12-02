#!/usr/bin/env python3
"""
Meeting Transcript Summarizer - Phase 2
Uses local LLM (Ollama) or OpenAI to generate structured meeting notes
"""

import json
import os
import sys
from datetime import datetime
from pathlib import Path

# Configuration
CONFIG_FILE = Path(__file__).parent.parent / "config" / "summarizer-config.json"
OUTPUT_DIR = Path(__file__).parent.parent / "output" / "summaries"

DEFAULT_CONFIG = {
    "engine": "ollama",  # or "openai"
    "model": "llama3.1:8b",
    "openai_api_key": "",
    "output_dir": str(OUTPUT_DIR)
}

def load_config():
    """Load configuration from file or use defaults"""
    if CONFIG_FILE.exists():
        with open(CONFIG_FILE) as f:
            config = json.load(f)
            return {**DEFAULT_CONFIG, **config}
    return DEFAULT_CONFIG

def extract_speakers(transcript_lines):
    """Extract unique speakers from transcript"""
    speakers = set()
    for line in transcript_lines:
        if "|" in line:
            parts = line.split("|", 1)
            if len(parts) > 1:
                # Extract speaker name (e.g., "1|You:" -> "You")
                speaker_part = parts[1].split(":", 1)[0].strip()
                speaker = speaker_part.replace("Others", "Others")
                speakers.add(speaker)
    return sorted(speakers)

def build_prompt(transcript_text, speakers, context=None):
    """Build the AI prompt for summarization"""
    
    context_info = ""
    if context and context.customer:
        context_info = f"""

PROJECT CONTEXT (use this to ground your analysis):
- Customer: {context.customer}
- Opportunity: {context.opportunity or 'Not specified'}
- Stage: {context.stage}
- Meeting Title: {context.meeting_title or 'Not specified'}
- Attendees from Calendar: {', '.join(context.attendees) if context.attendees else 'Not specified'}

Use this context to:
1. Correctly identify customer/opportunity names in the transcript
2. Relate action items to the opportunity stage
3. Flag questions that are critical for this stage
4. Generate more accurate summaries"""
    
    return f"""You are an expert meeting analyst. Analyze this meeting transcript and extract structured information.{context_info}

TRANSCRIPT:
{transcript_text[:15000]}  # Limit to avoid token limits

SPEAKERS IDENTIFIED: {', '.join(speakers) if speakers else 'Multiple speakers'}

Extract the following and return ONLY valid JSON:
{{
  "summary": "2-3 sentence executive summary",
  "decisions": ["list of key decisions made"],
  "action_items": [{{"task": "description", "owner": "person/team", "due": "date if mentioned"}}],
  "open_questions": ["unresolved questions"],
  "follow_ups": ["follow-up meetings or communications needed"],
  "project_context": {{
    "opportunity_name": "name if mentioned",
    "customer": "customer name if mentioned",
    "timeline": "any deadlines or timeline mentioned",
    "partners": ["partner organizations mentioned"]
  }},
  "sentiment": "positive/neutral/challenging",
  "key_topics": ["main discussion topics"]
}}

Be specific and actionable. If information is not present, use empty arrays or "Not specified"."""

def call_ollama(prompt, model="llama3.1:latest"):
    """Call local Ollama LLM"""
    try:
        import requests
    except ImportError:
        # Fallback to urllib if requests not available
        import urllib.request
        import json as json_lib
        
        try:
            data = json_lib.dumps({
                "model": model,
                "prompt": prompt,
                "stream": False,
                "format": "json"
            }).encode('utf-8')
            
            req = urllib.request.Request(
                "http://localhost:11434/api/generate",
                data=data,
                headers={"Content-Type": "application/json"}
            )
            with urllib.request.urlopen(req, timeout=120) as response:
                result = json_lib.loads(response.read().decode('utf-8'))
                return result["response"]
        except Exception as e:
            print(f"❌ Ollama error: {e}")
            return None
    
    try:
        response = requests.post(
            "http://localhost:11434/api/generate",
            json={
                "model": model,
                "prompt": prompt,
                "stream": False,
                "format": "json"
            },
            timeout=120
        )
        response.raise_for_status()
        return response.json()["response"]
    except requests.exceptions.ConnectionError:
        print("❌ Ollama not running. Start with: ollama serve")
        print("   Or install: brew install ollama")
        sys.exit(1)
    except Exception as e:
        print(f"❌ Ollama error: {e}")
        return None

def call_openai(prompt, api_key, model="gpt-4o-mini"):
    """Call OpenAI API"""
    try:
        import requests
    except ImportError:
        import urllib.request
        import json as json_lib
        
        try:
            data = json_lib.dumps({
                "model": model,
                "messages": [
                    {"role": "system", "content": "You are an expert meeting analyst. Return ONLY valid JSON."},
                    {"role": "user", "content": prompt}
                ],
                "temperature": 0.3
            }).encode('utf-8')
            
            req = urllib.request.Request(
                "https://api.openai.com/v1/chat/completions",
                data=data,
                headers={
                    "Authorization": f"Bearer {api_key}",
                    "Content-Type": "application/json"
                },
                method='POST'
            )
            with urllib.request.urlopen(req, timeout=120) as response:
                result = json_lib.loads(response.read().decode('utf-8'))
                return result["choices"][0]["message"]["content"]
        except Exception as e:
            print(f"❌ OpenAI error: {e}")
            return None
    
    try:
        response = requests.post(
            "https://api.openai.com/v1/chat/completions",
            headers={
                "Authorization": f"Bearer {api_key}",
                "Content-Type": "application/json"
            },
            json={
                "model": model,
                "messages": [
                    {"role": "system", "content": "You are an expert meeting analyst. Return ONLY valid JSON."},
                    {"role": "user", "content": prompt}
                ],
                "temperature": 0.3
            },
            timeout=120
        )
        response.raise_for_status()
        return response.json()["choices"][0]["message"]["content"]
    except Exception as e:
        print(f"❌ OpenAI error: {e}")
        return None

def format_markdown_notes(analysis, transcript_path, speakers, context=None):
    """Format analysis as Markdown meeting notes"""
    date_str = datetime.now().strftime("%Y-%m-%d %H:%M")
    
    # Start with context header if available
    if context:
        markdown = context.to_markdown()
    else:
        markdown = f"""# Meeting Summary - {date_str}

## Meeting Info
- **Customer:** Not identified
- **Opportunity:** Not identified
- **Date:** {date_str}
"""
    
    # Parse action items
    action_items_md = ""
    if analysis.get("action_items"):
        for item in analysis["action_items"]:
            owner = item.get("owner", "Unassigned")
            due = item.get("due", "")
            due_str = f" (Due: {due})" if due else ""
            action_items_md += f"- [ ] {item['task']} (Owner: {owner}{due_str})\n"
    else:
        action_items_md = "- No action items identified\n"
    
    # Parse decisions
    decisions_md = ""
    if analysis.get("decisions"):
        for decision in analysis["decisions"]:
            decisions_md += f"- {decision}\n"
    else:
        decisions_md = "- No formal decisions recorded\n"
    
    # Parse open questions
    questions_md = ""
    if analysis.get("open_questions"):
        for q in analysis["open_questions"]:
            questions_md += f"- ❓ {q}\n"
    else:
        questions_md = "- No open questions\n"
    
    # Parse follow-ups
    followups_md = ""
    if analysis.get("follow_ups"):
        for fu in analysis["follow_ups"]:
            followups_md += f"- [ ] {fu}\n"
    else:
        followups_md = "- No follow-ups identified\n"
    
    # Project context from AI analysis
    ctx = analysis.get("project_context", {})
    
    markdown += f"""
## Executive Summary
{analysis.get('summary', 'No summary available.')}

## Key Decisions
{decisions_md}
## Action Items
{action_items_md}
## Open Questions
{questions_md}
## Follow-ups
{followups_md}
## Project Context (from transcript)
- **Opportunity:** {ctx.get('opportunity_name', 'Not specified')}
- **Customer:** {ctx.get('customer', 'Not specified')}
- **Timeline:** {ctx.get('timeline', 'Not specified')}
- **Partners:** {', '.join(ctx.get('partners', [])) if ctx.get('partners') else 'None identified'}

## Meeting Details
- **Sentiment:** {analysis.get('sentiment', 'Unknown')}
- **Key Topics:** {', '.join(analysis.get('key_topics', []))}
- **Transcript:** `{transcript_path}`

---
*Generated by Meeting Bot - Phase 3*
"""
    return markdown

def main():
    if len(sys.argv) < 2:
        print("Usage: python3 summarize-meeting.py <transcript.txt>")
        print("       python3 summarize-meeting.py --latest")
        sys.exit(1)
    
    # Get transcript path
    if sys.argv[1] == "--latest":
        # Find most recent transcript
        transcript_dir = Path(__file__).parent.parent / "output"
        transcripts = sorted(transcript_dir.glob("meet_*.txt"), key=lambda p: p.stat().st_mtime, reverse=True)
        if not transcripts:
            print("❌ No transcripts found")
            sys.exit(1)
        transcript_path = transcripts[0]
        print(f"Using latest transcript: {transcript_path.name}")
    else:
        transcript_path = Path(sys.argv[1])
    
    if not transcript_path.exists():
        print(f"❌ Transcript not found: {transcript_path}")
        sys.exit(1)
    
    # Load transcript
    print(f"📄 Reading transcript: {transcript_path.name}")
    with open(transcript_path) as f:
        lines = f.readlines()
    
    # Extract speakers
    speakers = extract_speakers(lines)
    print(f"👥 Speakers identified: {', '.join(speakers)}")
    
    # Detect project context
    print(f"\n🔍 Detecting project context...")
    try:
        from detect_project import detect_project_context
        context = detect_project_context(str(transcript_path))
        print(f"✅ Project: {context.customer or 'Not identified'} ({context.source}, {context.confidence}% confidence)")
    except Exception as e:
        print(f"⚠️  Context detection failed: {e}")
        context = None
    
    # Build prompt with context
    transcript_text = "".join(lines)
    prompt = build_prompt(transcript_text, speakers, context)
    
    # Load config
    config = load_config()
    print(f"🤖 Using AI engine: {config['engine']} ({config['model']})")
    
    # Call AI
    print("🧠 Analyzing meeting...")
    if config["engine"] == "ollama":
        response = call_ollama(prompt, config["model"])
    else:
        if not config["openai_api_key"]:
            print("❌ OpenAI API key not configured")
            sys.exit(1)
        response = call_openai(prompt, config["openai_api_key"], config["model"])
    
    if not response:
        print("❌ Failed to get AI analysis")
        sys.exit(1)
    
    # Parse JSON response
    try:
        # Clean up response (sometimes LLMs add markdown code blocks)
        response = response.strip()
        if response.startswith("```json"):
            response = response[7:]
        if response.endswith("```"):
            response = response[:-3]
        analysis = json.loads(response.strip())
    except json.JSONDecodeError as e:
        print(f"❌ Failed to parse AI response as JSON: {e}")
        print(f"Raw response: {response[:500]}...")
        sys.exit(1)
    
    # Generate markdown
    markdown = format_markdown_notes(analysis, str(transcript_path), speakers, context)
    
    # Append full transcript
    with open(transcript_path) as f:
        transcript_content = f.read()
    markdown += f"\n\n---\n\n## Full Transcript\n\n```\n{transcript_content}\n```\n"
    
    # Save output
    output_dir = Path(config["output_dir"])
    output_dir.mkdir(parents=True, exist_ok=True)
    
    timestamp = transcript_path.stem.replace("meet_", "")
    output_file = output_dir / f"meeting-notes-{timestamp}.md"
    
    with open(output_file, "w") as f:
        f.write(markdown)
    
    print(f"✅ Meeting notes saved to: {output_file}")
    print(f"\n📋 Summary:")
    print(f"   - {len(analysis.get('decisions', []))} decisions")
    print(f"   - {len(analysis.get('action_items', []))} action items")
    print(f"   - {len(analysis.get('open_questions', []))} open questions")
    print(f"\n📖 View with: cat {output_file}")

if __name__ == "__main__":
    main()
