#!/usr/bin/env python3
"""
Professional Learning Roadmap Generator
This script takes a user's desired skill and generates a complete professional roadmap
based on the template created.
"""

import os
import sys
from datetime import datetime


def load_template():
    """Load the roadmap template from file."""
    try:
        with open('/workspace/roadmap_template.md', 'r', encoding='utf-8') as f:
            return f.read()
    except FileNotFoundError:
        print("Error: Roadmap template not found!")
        return None


def generate_roadmap(skill_name):
    """Generate a personalized roadmap for the given skill."""
    template = load_template()
    if template is None:
        return None
    
    # Replace the placeholder with the actual skill name
    personalized_roadmap = template.replace('[USER_SKILL]', skill_name)
    
    # Additional replacements to make the roadmap more personalized
    # These replacements help fill in some of the placeholder projects with skill-specific content
    personalized_roadmap = personalized_roadmap.replace(
        '[Simple beginner project related to USER_SKILL]', 
        f'Simple {skill_name} project for beginners'
    )
    personalized_roadmap = personalized_roadmap.replace(
        '[Basic application of USER_SKILL concepts]', 
        f'Basic application of {skill_name} concepts'
    )
    personalized_roadmap = personalized_roadmap.replace(
        '[Integration of multiple concepts learned]', 
        f'Project integrating multiple {skill_name} concepts'
    )
    personalized_roadmap = personalized_roadmap.replace(
        '[Intermediate complexity project]', 
        f'Intermediate {skill_name} project'
    )
    personalized_roadmap = personalized_roadmap.replace(
        '[Application-focused project]', 
        f'{skill_name} application-focused project'
    )
    personalized_roadmap = personalized_roadmap.replace(
        '[Problem-solving oriented project]', 
        f'{skill_name} problem-solving project'
    )
    personalized_roadmap = personalized_roadmap.replace(
        '[Comprehensive solution to real-world problem]', 
        f'Comprehensive {skill_name} solution to real-world problem'
    )
    personalized_roadmap = personalized_roadmap.replace(
        '[Industry-standard project implementation]', 
        f'Industry-standard {skill_name} project'
    )
    personalized_roadmap = personalized_roadmap.replace(
        '[Innovative application of skills]', 
        f'Innovative {skill_name} application'
    )
    personalized_roadmap = personalized_roadmap.replace(
        '[Professional portfolio piece #1]', 
        f'Professional {skill_name} portfolio project #1'
    )
    personalized_roadmap = personalized_roadmap.replace(
        '[Professional portfolio piece #2]', 
        f'Professional {skill_name} portfolio project #2'
    )
    personalized_roadmap = personalized_roadmap.replace(
        '[Professional portfolio piece #3]', 
        f'Professional {skill_name} portfolio project #3'
    )
    
    return personalized_roadmap


def save_roadmap(roadmap, skill_name):
    """Save the generated roadmap to a file."""
    # Create a safe filename
    safe_skill_name = "".join(c for c in skill_name if c.isalnum() or c in (' ', '-', '_')).rstrip()
    safe_skill_name = safe_skill_name.replace(' ', '_').replace('-', '_')
    
    filename = f'/workspace/{safe_skill_name}_Roadmap.md'
    
    with open(filename, 'w', encoding='utf-8') as f:
        f.write(roadmap)
    
    print(f"Roadmap saved to: {filename}")
    return filename


def main():
    if len(sys.argv) != 2:
        print("Usage: python generate_roadmap.py '<skill_name>'")
        print("Example: python generate_roadmap.py 'Python Programming'")
        return 1
    
    skill_name = sys.argv[1]
    
    print(f"Generating professional roadmap for: {skill_name}")
    roadmap = generate_roadmap(skill_name)
    
    if roadmap is None:
        return 1
    
    filename = save_roadmap(roadmap, skill_name)
    
    print(f"\n✅ Professional roadmap for '{skill_name}' has been generated successfully!")
    print(f"📁 File location: {filename}")
    print(f"📅 Generated on: {datetime.now().strftime('%B %d, %Y')}")
    
    return 0


if __name__ == "__main__":
    sys.exit(main())