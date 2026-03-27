#!/usr/bin/env python3
import sys

filename = sys.argv[1]
with open(filename, 'r') as f:
    content = f.read()

before = content.count('Adding symbols based on cold')

block1 = '        assert(Function->getLayout().isHotColdSplit() &&\n               "Adding symbols based on cold fragment when there are more than "\n               "2 fragments");\n'
block2 = '      assert(Function->getLayout().isHotColdSplit() &&\n             "Adding symbols based on cold fragment when there are more than "\n             "2 fragments");\n'

content = content.replace(block1, '')
content = content.replace(block2, '')

after = content.count('Adding symbols based on cold')
print(f"Removed {before - after} assert blocks (before={before}, after={after})")

with open(filename, 'w') as f:
    f.write(content)
