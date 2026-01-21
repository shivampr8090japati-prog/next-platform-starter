#!/bin/bash

echo "==========================================================="
echo "    Professional Learning Roadmap Generator - DEMO"
echo "==========================================================="
echo ""
echo "This system generates comprehensive learning roadmaps for any skill."
echo "Each roadmap follows a structured path from Beginner to Professional level."
echo ""
echo "Files created:"
echo "- roadmap_template.md : The master template"
echo "- generate_roadmap.py : The generation script"
echo "- [SKILL]_Roadmap.md : Generated roadmaps for specific skills"
echo ""

echo "Let's demonstrate with a few example skills:"
echo ""

echo "1. Generating roadmap for 'Data Science'..."
python generate_roadmap.py "Data Science"
echo ""

echo "2. Generating roadmap for 'Web Development'..."
python generate_roadmap.py "Web Development"
echo ""

echo "3. Generating roadmap for 'Machine Learning'..."
python generate_roadmap.py "Machine Learning"
echo ""

echo "==========================================================="
echo "Demo completed! Here are the generated roadmap files:"
echo "==========================================================="

ls -la *_Roadmap.md

echo ""
echo "To generate your own roadmap, run:"
echo "python generate_roadmap.py \"Your Desired Skill\""
echo ""
echo "Example:"
echo "python generate_roadmap.py \"Digital Marketing\""
echo ""