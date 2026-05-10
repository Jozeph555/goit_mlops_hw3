import torch
import torchvision

# Load a pretrained MobileNetV2 model with ImageNet weights
model = torchvision.models.mobilenet_v2(
    weights=torchvision.models.MobileNet_V2_Weights.IMAGENET1K_V1
)
model.eval()  # Set model to evaluation mode

# Create a sample input tensor matching the model's expected input shape
example_input = torch.randn(1, 3, 224, 224)

# Trace the model to create a TorchScript version
traced_model = torch.jit.trace(model, example_input)

# Save the traced TorchScript model to a file
torch.jit.save(traced_model, "model.pt")