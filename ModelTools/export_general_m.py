from pathlib import Path
import json,torch
from ultralytics import YOLOE
torch.set_num_threads(4)
names=json.loads(Path('classes.json').read_text())
if 'smartwatch' not in names:names.append('smartwatch')
Path('classes.json').write_text(json.dumps(names,indent=2))
m=YOLOE('yoloe-11m.yaml').load('yoloe-11m-seg.pt');m.set_classes(names,m.get_text_pe(names));m.save('GeneralDetectorM.pt');m.save_prompt_embeddings('general-prompts.npz')
print(m.export(format='coreml',imgsz=640,nms=True,quantize=16,device='cpu',batch=1,dynamic=False,conf=.25,iou=.45))
