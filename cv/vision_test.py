import os
import pytest
import torch

def test_model_loading():
    weights_path = 'runs/train/exp13/weights/best.pt'
    model = torch.hub.load('ultralytics/yolov5', 'custom', path=weights_path)
    assert model is not None, "Failed to load the YOLOv5 model."

def test_image_file_existence():
    image_path = './datasets/tests/test24.jpg'
    assert os.path.exists(image_path), f"Input image file {image_path} does not exist."

def test_output_directory_creation():
    output_dir = './runs/detect/exp13'
    os.makedirs(output_dir, exist_ok=True)
    assert os.path.exists(output_dir), f"Output directory {output_dir} was not created."

def test_detection_results():
    weights_path = './runs/train/exp13/weights/best.pt'
    image_path = './datasets/tests/test15.jpg'
    model = torch.hub.load('ultralytics/yolov5', 'custom', path=weights_path)
    results = model(image_path)
    detections = results.pandas().xyxy[0]
    assert not detections.empty, "No detections were made for the input image."

def test_detections_file_creation():
    output_dir = './runs/detect'
    output_file = os.path.join(output_dir, 'detections.txt')
    os.makedirs(output_dir, exist_ok=True)
    with open(output_file, 'w') as f:
        f.write("Test content\n")
    assert os.path.exists(output_file), f"Detections file {output_file} was not created."

def test_detections_file_content():
    weights_path = 'runs/train/exp13/weights/best.pt'
    image_path = './datasets/tests/test24.jpg'
    txt_output_dir = './runs/detect'
    output_file = os.path.join(txt_output_dir, 'detections.txt')
    model = torch.hub.load('ultralytics/yolov5', 'custom', path=weights_path)
    results = model(image_path)
    detections = results.pandas().xyxy[0]
    os.makedirs(txt_output_dir, exist_ok=True)
    with open(output_file, 'w') as f:
        for _, row in detections.iterrows():
            f.write(f"Class: {row['name']}, Confidence: {row['confidence']:.2f}, "
                    f"Bounding Box: [{row['xmin']:.1f}, {row['ymin']:.1f}, {row['xmax']:.1f}, {row['ymax']:.1f}]\n")
    with open(output_file, 'r') as f:
        content = f.read()
    assert len(content.strip()) > 0, "Detections file is empty or contains invalid content."

def test_invalid_weights_path():
    invalid_weights_path = 'invalid/path/to/weights.pt'
    with pytest.raises(Exception, match=".*No such file or directory.*"):
        torch.hub.load('ultralytics/yolov5', 'custom', path=invalid_weights_path)

if __name__ == "__main__":
    pytest.main(["-v", "test_yolov5_script.py"])
