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
    query = {
        "$or": [
            {"name": {"$regex": "(?<!\S)"+q+"(?!\S)", "$options": "i"}},
            {"scientificName": {"$regex": "(?<!\S)"+q+"(?!\S)", "$options": "i"}},
            {"description": {"$regex": "(?<!\S)"+q+"(?!\S)", "$options": "i"}},
            {"medicalInfo": {"$regex": "(?<!\S)"+q+"(?!\S)", "$options": "i"}}
        ]
    }
    collation = {
        "locale": "vi",
        "strength": 1
    }
    results = list(collection.find(query, collation=collation))
    for r in results:
        r.pop('_id', None)
    client.close()
    return results
