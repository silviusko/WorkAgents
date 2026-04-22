#!/usr/bin/env python3
"""
Generate overall coverage report.

Usage:
    python3 generate_coverage_report.py [xml_path]

Example:
    python3 generate_coverage_report.py
    python3 generate_coverage_report.py my_custom_report.xml
"""

import xml.etree.ElementTree as ET
import sys
import os

DEFAULT_XML_PATH = 'build/reports/kover/report.xml'

def generate_coverage_report(xml_path):
    """Generate overall coverage report."""
    if not os.path.exists(xml_path):
        print(f"Error: XML file not found: {xml_path}")
        print("Please generate coverage report first:")
        print("  ./gradlew koverXmlReport")
        sys.exit(1)
    
    try:
        tree = ET.parse(xml_path)
        root = tree.getroot()
        
        print('=== Kover Coverage Report ===\n')
        
        # Overall statistics
        total_counters = root.find('.//counter[@type="INSTRUCTION"]')
        if total_counters is not None:
            total_instruction = int(total_counters.get('missed', 0)) + int(total_counters.get('covered', 0))
            total_covered = int(total_counters.get('covered', 0))
            overall_pct = (total_covered / total_instruction * 100) if total_instruction > 0 else 0
            print(f'Overall Instruction Coverage: {total_covered}/{total_instruction} ({overall_pct:.1f}%)\n')
        
        # Group by package
        package_stats = {}
        for package in root.findall('.//package'):
            package_name = package.get('name', '')
            package_counters = package.findall('.//counter')
            
            instruction_missed = 0
            instruction_covered = 0
            line_missed = 0
            line_covered = 0
            
            for counter in package_counters:
                counter_type = counter.get('type')
                missed = int(counter.get('missed', 0))
                covered = int(counter.get('covered', 0))
                
                if counter_type == 'INSTRUCTION':
                    instruction_missed += missed
                    instruction_covered += covered
                elif counter_type == 'LINE':
                    line_missed += missed
                    line_covered += covered
            
            if instruction_covered + instruction_missed > 0:
                package_stats[package_name] = {
                    'instruction': (instruction_covered, instruction_missed),
                    'line': (line_covered, line_missed)
                }
        
        # Sort by coverage (lowest first)
        sorted_packages = sorted(
            package_stats.items(), 
            key=lambda x: x[1]['instruction'][0] / (x[1]['instruction'][0] + x[1]['instruction'][1]) * 100
        )
        
        print('Package Coverage Summary:')
        for package_name, stats in sorted_packages:
            inst_covered, inst_missed = stats['instruction']
            line_covered, line_missed = stats['line']
            
            inst_pct = (inst_covered / (inst_covered + inst_missed) * 100) if (inst_covered + inst_missed) > 0 else 0
            line_pct = (line_covered / (line_covered + line_missed) * 100) if (line_covered + line_missed) > 0 else 0
            
            print(f'\n  {package_name}:')
            print(f'    Instruction: {inst_covered}/{inst_covered + inst_missed} ({inst_pct:.1f}%)\n')
            print(f'    Line: {line_covered}/{line_covered + line_missed} ({line_pct:.1f}%)\n')
        
        print()
            
    except ET.ParseError as e:
        print(f"Error: Failed to parse XML file: {e}")
        sys.exit(1)
    except Exception as e:
        print(f"Error: {e}")
        sys.exit(1)

if __name__ == "__main__":
    xml_path = sys.argv[1] if len(sys.argv) > 1 else DEFAULT_XML_PATH
    generate_coverage_report(xml_path)
