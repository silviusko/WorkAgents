#!/usr/bin/env python3
"""
Find classes with coverage below a threshold.

Usage:
    python3 find_low_coverage.py [threshold] [xml_path]
    python3 find_low_coverage.py <xml_path> (uses default threshold)

Example:
    python3 find_low_coverage.py 80
    python3 find_low_coverage.py my_custom_report.xml
    python3 find_low_coverage.py 70 my_custom_report.xml
"""

import xml.etree.ElementTree as ET
import sys
import os

DEFAULT_XML_PATH = 'build/reports/kover/report.xml'
DEFAULT_THRESHOLD = 80

def find_low_coverage_classes(xml_path, threshold):
    """Find classes with coverage below threshold."""
    if not os.path.exists(xml_path):
        print(f"Error: XML file not found: {xml_path}")
        print("Please generate coverage report first:")
        print("  ./gradlew koverXmlReport")
        sys.exit(1)
    
    try:
        tree = ET.parse(xml_path)
        root = tree.getroot()
        
        low_coverage_classes = []
        
        for package in root.findall('.//package'):
            for class_elem in package.findall('.//class'):
                class_name = class_elem.get('name', '')
                
                # Exclude inner classes
                if '$' not in class_name:
                    counters = class_elem.findall('.//counter')
                    for counter in counters:
                        counter_type = counter.get('type')
                        if counter_type == 'INSTRUCTION':
                            missed = int(counter.get('missed', 0))
                            covered = int(counter.get('covered', 0))
                            total = missed + covered
                            percentage = (covered / total * 100) if total > 0 else 0
                            
                            if percentage < threshold:
                                low_coverage_classes.append({
                                    'class': class_name,
                                    'package': package.get('name', ''),
                                    'coverage': percentage,
                                    'covered': covered,
                                    'total': total
                                })
                            break
        
        if not low_coverage_classes:
            print(f"No classes found with coverage below {threshold}%")
            return
        
        # Sort by coverage (lowest first)
        low_coverage_classes.sort(key=lambda x: x['coverage'])
        
        print(f'Low Coverage Classes (< {threshold}%):')
        print(f'Total: {len(low_coverage_classes)} classes\n')
        
        for cls in low_coverage_classes:
            print(f"  {cls['class']}")
            print(f"    Package: {cls['package']}")
            print(f"    Coverage: {cls['coverage']:.1f}% ({cls['covered']}/{cls['total']})")
            print()
            
    except ET.ParseError as e:
        print(f"Error: Failed to parse XML file: {e}")
        sys.exit(1)
    except Exception as e:
        print(f"Error: {e}")
        sys.exit(1)

if __name__ == "__main__":
    threshold = DEFAULT_THRESHOLD
    xml_path = DEFAULT_XML_PATH
    
    args = sys.argv[1:] # Exclude script name
    
    if len(args) > 0:
        # Try to parse first arg as threshold
        try:
            potential_threshold = int(args[0])
            threshold = potential_threshold
            # If there's a second arg, it must be xml_path
            if len(args) > 1:
                xml_path = args[1]
        except ValueError:
            # If first arg is not an int, assume it's xml_path
            xml_path = args[0]
            # If there's a second arg here, it's an error (e.g., "script xml_path other_arg")
            if len(args) > 1:
                print("Usage: python3 find_low_coverage.py [threshold] [xml_path]")
                print("       python3 find_low_coverage.py <xml_path> (uses default threshold)")
                sys.exit(1)

    find_low_coverage_classes(xml_path, threshold)