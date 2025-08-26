from fastapi import APIRouter, UploadFile, File
from fastapi.responses import JSONResponse
from PIL import Image
import io
from app.models.classifier import ONNXImageClassifier, class_names
from app.models.mongo import find_info_by_classname, search_info

router = APIRouter()

model = ONNXImageClassifier("app/mobilenet_v2.onnx")

@router.post("/predict")
async def predict(file: UploadFile = File(...)):
    contents = await file.read()
    image = Image.open(io.BytesIO(contents)).convert("RGB")
    pred_index = model.predict(image)
    pred_label = class_names[pred_index]
    info = find_info_by_classname(pred_label)
    if info:
        info.pop('_id', None)
        return JSONResponse(content={"prediction": pred_label, "info": info})
    else:
        return JSONResponse(content={"prediction": pred_label, "info": None})

@router.get("/search")
async def search(q: str):
    results = search_info(q)
    return JSONResponse(content={"results": results})
