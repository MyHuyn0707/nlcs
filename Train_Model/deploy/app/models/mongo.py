from pymongo import MongoClient

def get_mongo_client(uri="mongodb://localhost:27017/"):
    return MongoClient(uri)

def find_info_by_classname(class_name, db_name="mevnv", collection_name="posts"):
    client = get_mongo_client()
    db = client[db_name]
    collection = db[collection_name]
    result = collection.find_one({"className": class_name})
    client.close()
    return result

def search_info(q, db_name="mevnv", collection_name="posts"):
    client = get_mongo_client()
    db = client[db_name]
    collection = db[collection_name]
    # Tìm kiếm bất kỳ thông tin nào chứa từ khoá trong các trường
    query = {
        "$or": [
            {"name": {"$regex": q, "$options": "i"}},
            {"scientificName": {"$regex": q, "$options": "i"}},
            {"description": {"$regex": q, "$options": "i"}},
            {"medicalInfo": {"$regex": q, "$options": "i"}}
        ]
    }
    results = list(collection.find(query))
    for r in results:
        r.pop('_id', None)
    client.close()
    return results
