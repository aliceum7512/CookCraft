import torch
import os

weights_path = './runs/train/exp14/weights/best.pt' 
image_path = './datasets/tests/test24.jpg'  
output_dir = './runs/detect/exp' 
txt_output_dir = './runs/detect'

model = torch.hub.load('ultralytics/yolov5', 'custom', path=weights_path)

results = model(image_path)

results.save(save_dir=output_dir)

detections = results.pandas().xyxy[0] 

os.makedirs(output_dir, exist_ok=True)  
output_file = os.path.join(txt_output_dir, 'detections.txt')

with open(output_file, 'w') as f:
    for _, row in detections.iterrows():
        f.write(f"Class: {row['name']}, Confidence: {row['confidence']:.2f}, "
                f"Bounding Box: [{row['xmin']:.1f}, {row['ymin']:.1f}, {row['xmax']:.1f}, {row['ymax']:.1f}]\n")

print(f"Detections saved to {output_file}")
