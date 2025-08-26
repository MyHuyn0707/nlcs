import onnxruntime as ort
import numpy as np
import cv2

class ONNXImageClassifier:
    def __init__(self, model_path: str):
        self.session = ort.InferenceSession(model_path, providers=["CPUExecutionProvider"])
        self.input_name = self.session.get_inputs()[0].name
        self.output_name = self.session.get_outputs()[0].name

    def preprocess(self, image: np.ndarray) -> np.ndarray:
        img = cv2.cvtColor(image, cv2.COLOR_RGB2BGR) # If image is from PIL (RGB), convert to BGR
        img = cv2.resize(img, (224, 224))
        img = img.astype(np.float32) / 255.0
        img = (img - 0.5) / 0.5
        img = np.transpose(img, (2, 0, 1)) # HWC -> CHW
        img = np.expand_dims(img, axis=0) # Add batch dim
        return img.astype(np.float32)

    def predict(self, pil_image) -> int:
        image_np = np.array(pil_image) # Convert PIL.Image to np.ndarray
        img_tensor = self.preprocess(image_np)
        output = self.session.run([self.output_name], {self.input_name: img_tensor})[0]
        pred = int(np.argmax(output, axis=1)[0])
        return pred

# Danh sách class_names
class_names = [
    'bongBong', 'caGaiLeo', 'cangCua', 'cayOi', 'damBut', 'hoaNguSac',
    'laLot', 'laTiaTo', 'meRung', 'rauChai', 'rauDiepCa', 'rauMa',
    'saiDat', 'songDoi', 'thuocDoi'
]
