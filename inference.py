import sys
import torch
from torchvision import transforms
from PIL import Image

import urllib.request

# Load ImageNet class names
urllib.request.urlretrieve('https://raw.githubusercontent.com/pytorch/hub/master/imagenet_classes.txt', 'imagenet_classes.txt')
with open('imagenet_classes.txt', 'r') as f:
    classes = [line.strip() for line in f.readlines()]

# Load the model
model = torch.jit.load('model.pt')
model.eval()

# Get image path from command line
if len(sys.argv) < 2:
    print("Usage: python inference.py <image_path>")
    sys.exit(1)
image_path = sys.argv[1]

# Load and prepare the image
img = Image.open(image_path).convert('RGB')
transform = transforms.Compose([
    transforms.Resize(256),
    transforms.CenterCrop(224),
    transforms.ToTensor(),
    transforms.Normalize(mean=[0.485, 0.456, 0.406], std=[0.229, 0.224, 0.225])
])
img_tensor = transform(img).unsqueeze(0)

# Run inference
with torch.no_grad():
    output = model(img_tensor)
    _, indices = torch.topk(output, 3)
    top_classes = [classes[idx] for idx in indices[0]]

# Output top-3 classes
for i, cls in enumerate(top_classes, 1):
    print(f"{i}. {cls}")
