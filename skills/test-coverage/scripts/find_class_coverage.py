#!/usr/bin/env python3
"""
Find coverage for a specific class.

Usage:
    python3 find_class_coverage.py <class_name_pattern> [xml_path]

Example:
    python3 find_class_coverage.py MyClassDelegate
    python3 find_class_coverage.py MyClassDelegate my_custom_report.xml
"""

import xml.etree.ElementTree as ET
import sys
import os

DEFAULT_XML_PATH = 'build/reports/kover/report.xml'

def find_class_coverage(xml_path, class_name_pattern):
    """Find coverage for classes matching the pattern."""
    if not os.path.exists(xml_path):
        print(f"Error: XML file not found: {xml_path}")
        print("Please generate coverage report first:")
        print("  ./gradlew koverXmlReport")
        sys.exit(1)
    
    try:
        tree = ET.parse(xml_path)
        root = tree.getroot()
        
        found_classes = []
        for package in root.findall('.//package'):
            for class_elem in package.findall('.//class'):
                class_name = class_elem.get('name', '')
                
                # Exclude inner classes and lambdas
                if (class_name_pattern in class_name and 
                    '$' not in class_name and
                    'lambda' not in class_name):
                    found_classes.append((package, class_elem))
        
        if not found_classes:
            print(f"No classes found matching pattern: {class_name_pattern}")
            sys.exit(1)
        
        for package, class_elem in found_classes:
            print_coverage_summary(package, class_elem)
            
    except ET.ParseError as e:
        print(f"Error: Failed to parse XML file: {e}")
        sys.exit(1)
    except Exception as e:
        print(f"Error: {e}")
        sys.exit(1)

def print_coverage_summary(package, class_elem):
    """Print coverage summary for a class."""
    print(f'\nPackage: {package.get("name", "N/A")}')
    print(f'Class: {class_elem.get("name", "N/A")}')
    print(f'Source file: {class_elem.get("sourcefilename", "N/A")}')
    
    # Get class-level coverage
    class_counters = class_elem.findall('.//counter')
    if class_counters:
        print('Class-level Coverage:')
        for counter in class_counters:
            counter_type = counter.get('type')
            missed = int(counter.get('missed', 0))
            covered = int(counter.get('covered', 0))
            total = missed + covered
            percentage = (covered / total * 100) if total > 0 else 0
            print(f'  {counter_type}: {covered}/{total} ({percentage:.1f}%)')
    
    # Get methods
    methods = class_elem.findall('.//method')
    print(f'Methods: {len(methods)}')
    
    # Show uncovered methods
    uncovered_methods = []
    for method in methods:
        method_name = method.get('name', 'Unknown')
        method_line = method.get('line', 'N/A')
        
        method_counters = method.findall('.//counter')
        is_covered = True
        for counter in method_counters:
            counter_type = counter.get('type')
            missed = int(counter.get('missed', 0))
            if missed > 0 and counter_type == 'INSTRUCTION':
                is_covered = False
                break
        
        if not is_covered:
            uncovered_methods.append((method_name, method_line))
    
    if uncovered_methods:
        print('Uncovered Methods:')
        for method_name, method_line in uncovered_methods:
            print(f'  - {method_name} (line {method_line})')

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python3 find_class_coverage.py <class_name_pattern> [xml_path]")
        print("\nExample:")
        print("  python3 find_class_coverage.py MyClassDelegate")
        sys.exit(1)
    
    class_pattern = sys.argv[1]
    xml_path = sys.argv[2] if len(sys.argv) > 2 else DEFAULT_XML_PATH
    
    find_class_coverage(xml_path, class_pattern)
