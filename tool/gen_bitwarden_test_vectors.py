"""生成 test/fixtures/bitwarden/ 下设了文件密码的 Bitwarden 导出样本。

和 Dart 的实现分开写，用 Python 的 cryptography 库按 Bitwarden 的算法
（bitwarden/sdk-internal 的 kdf.rs、stretch_key、AES-256-CBC + HMAC-SHA256）加密，
用来核对 Dart 这边的解密。文件密码是 "correct horse 电池"。

用法：python3 tool/gen_bitwarden_test_vectors.py > vectors.json，再拆成两个文件。
"""
import os, json, base64, hashlib, hmac
from cryptography.hazmat.primitives.ciphers import Cipher, algorithms, modes
from cryptography.hazmat.primitives import padding
from cryptography.hazmat.primitives.kdf.argon2 import Argon2id

def expand(prk, info):
    return hmac.new(prk, info.encode() + b'\x01', hashlib.sha256).digest()

def enc(plain, ek, mk):
    iv = os.urandom(16)
    p = padding.PKCS7(128).padder(); data = p.update(plain) + p.finalize()
    e = Cipher(algorithms.AES(ek), modes.CBC(iv)).encryptor(); ct = e.update(data) + e.finalize()
    mac = hmac.new(mk, iv + ct, hashlib.sha256).digest()
    b = lambda x: base64.b64encode(x).decode()
    return f"2.{b(iv)}|{b(ct)}|{b(mac)}"

def make(password, plaintext, kdf):
    salt = base64.b64encode(os.urandom(16)).decode()
    if kdf == 0:
        it = 5000
        key = hashlib.pbkdf2_hmac('sha256', password.encode(), salt.encode(), it, 32)
        extra = {"kdfIterations": it, "kdfType": 0}
    else:
        it, mem, par = 2, 16, 1
        key = Argon2id(salt=hashlib.sha256(salt.encode()).digest(), length=32, iterations=it, lanes=par, memory_cost=mem*1024).derive(password.encode())
        extra = {"kdfIterations": it, "kdfType": 1, "kdfMemory": mem, "kdfParallelism": par}
    ek, mk = expand(key, 'enc'), expand(key, 'mac')
    out = {"encrypted": True, "passwordProtected": True, "salt": salt, **extra,
           "encKeyValidation_DO_NOT_EDIT": enc(b"9b0a1c2d-3e4f-4a5b-8c6d-7e8f9a0b1c2d", ek, mk),
           "data": enc(json.dumps(plaintext, ensure_ascii=False).encode(), ek, mk)}
    return out

plain = {"encrypted": False,
  "folders": [{"id": "f1", "name": "工作"}],
  "items": [
    {"id": "i1", "folderId": "f1", "type": 1, "name": "GitHub", "favorite": True, "notes": None,
     "login": {"username": "alice", "password": " s3cret ", "totp": "JBSWY3DPEHPK3PXP", "uris": [{"uri": "https://github.com"}]}},
    {"id": "i2", "folderId": None, "type": 3, "name": "Visa", "notes": None,
     "card": {"cardholderName": "Alice", "number": "4111 1111 1111 1111", "expMonth": "6", "expYear": "2030", "code": "123", "brand": "Visa"}}]}
print(json.dumps({"pbkdf2": make("correct horse 电池", plain, 0), "argon2id": make("correct horse 电池", plain, 1)}, ensure_ascii=False, indent=2))
