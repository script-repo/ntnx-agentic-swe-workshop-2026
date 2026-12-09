import hashlib
from evals.check_report import validate,ROOT,app_hash

def fixture():
    # Synthetic schema fixture only; never a real-model report.
    cases=[dict(id=f"S{i:02}",product=True,issue_type=True,urgency=True,flags=True,deadline=True,tone=True,pending=False) for i in range(1,31)]
    return dict(app_sha256=app_hash(),n=30,mode="real",model="TEST-FIXTURE-NOT-A-MODEL",dataset_sha256=hashlib.sha256((ROOT/"labelled-complaints.csv").read_bytes()).hexdigest(),product_accuracy=1,issue_type_accuracy=1,urgency_accuracy=1,flags_accuracy=1,deadline_cases=30,deadline_correct=30,tone_violations=0,pending_cases=0,cases=cases)

def test_complete_schema_fixture_passes(): assert not validate(fixture())
def test_incomplete_report_fails(): assert validate({"product_accuracy":1,"issue_type_accuracy":1,"tone_violations":0})
def test_mock_fails(): assert validate({**fixture(),"mode":"mock"})
def test_tampered_aggregate_fails(): assert validate({**fixture(),"product_accuracy":.9})
def test_bad_deadline_fails(): assert validate({**fixture(),"deadline_correct":29})
def test_stale_dataset_fails(): assert validate({**fixture(),"dataset_sha256":"old"})

def test_changed_app_fails(): assert validate({**fixture(),"app_sha256":"old"})
