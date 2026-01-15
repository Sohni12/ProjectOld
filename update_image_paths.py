import os
import re

def update_image_paths(directory):
    """Update all image paths from 'assets/images/' to 'images/' in Dart files"""
    
    # Find all Dart files
    dart_files = []
    for root, dirs, files in os.walk(directory):
        for file in files:
            if file.endswith('.dart'):
                dart_files.append(os.path.join(root, file))
    
    updated_count = 0
    
    for file_path in dart_files:
        try:
            with open(file_path, 'r', encoding='utf-8') as f:
                content = f.read()
            
            # Count occurrences before replacement
            old_count = content.count("'assets/images/")
            
            if old_count > 0:
                # Replace all occurrences
                new_content = content.replace("'assets/images/", "'images/")
                
                # Write back to file
                with open(file_path, 'w', encoding='utf-8') as f:
                    f.write(new_content)
                
                updated_count += 1
                print(f"Updated {file_path} ({old_count} replacements)")
                
        except Exception as e:
            print(f"Error processing {file_path}: {e}")
    
    print(f"\nTotal files updated: {updated_count}")

if __name__ == "__main__":
    # Update paths in the lib directory
    lib_dir = "lib"
    if os.path.exists(lib_dir):
        print("Updating image paths in lib directory...")
        update_image_paths(lib_dir)
    else:
        print("lib directory not found")

