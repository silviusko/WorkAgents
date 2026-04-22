#!/usr/bin/env python3
"""
Check coverage for a specific package.

Usage:
    python3 check_package_coverage.py <package_path> [xml_path]

Example:
    python3 check_package_coverage.py com/mycompany/project/feature/viewmodel
"""

import xml.etree.ElementTree as ET
import sys
import os

DEFAULT_XML_PATH = 'build/reports/kover/report.xml'

def check_package_coverage(xml_path, target_package):
    """Check coverage for a specific package."""
    if not os.path.exists(xml_path):
        print(f"Error: XML file not found: {xml_path}")
        print("Please generate coverage report first:")
        print("  ./gradlew koverXmlReport")
        sys.exit(1)
    
    try:
        tree = ET.parse(xml_path)
        root = tree.getroot()
        
        found = False
        for package in root.findall('.//package'):
            if package.get('name') == target_package:
                found = True
                line_covered = int(package.get('line-covered', '0'))
                line_missed = int(package.get('line-missed', '0'))
                total = line_covered + line_missed
                coverage = (line_covered / total * 100) if total > 0 else 0
                
                print(f'Package: {target_package}')
                print(f'Coverage: {coverage:.1f}% ({line_covered}/{total})')
                break
        
        if not found:
            print(f"Error: Package '{target_package}' not found in coverage report")
            sys.exit(1)
            
    except ET.ParseError as e:
        print(f"Error: Failed to parse XML file: {e}")
        sys.exit(1)
    except Exception as e:
        print(f"Error: {e}")
        sys.exit(1)

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python3 check_package_coverage.py <package_path> [xml_path]")
        print("\nExample:")
        print("  python3 check_package_coverage.py com/mycompany/project/feature/viewmodel")
        sys.exit(1)
    
    target_package = sys.argv[1]
    xml_path = sys.argv[2] if len(sys.argv) > 2 else DEFAULT_XML_PATH
    
    check_package_coverage(xml_path, target_package)
