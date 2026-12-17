# swdesign-hw2-224807

좌석 예약 API의 태그 기반 릴리스 자동화와 블루그린 무중단 배포

- API: `GET /health` (상태, 판 번호), `GET /seats` (빈 좌석 목록)
- 이미지: `ghcr.io/skghco/swdesign-hw2-224807`

## 파일 구성

```
app/main.py                    API (FastAPI)
tests/test_main.py             테스트
Dockerfile                     이미지 빌드
.github/workflows/release.yml  태그 push 시 테스트 → 빌드 → ghcr.io 업로드
deploy/nginx/seat.conf         nginx 프록시 설정 (8080)
deploy/switch.sh               블루그린 전환 스크립트
deploy/measure.sh              전환 중 실패 응답 수 측정
```

## 1. 릴리스

`v`로 시작하는 태그를 push하면 GitHub Actions가 테스트를 먼저 실행하고, 통과했을 때만 이미지를 빌드해 태그와 같은 판 번호로 ghcr.io에 올린다.

```bash
git tag v0.1.0
git push origin v0.1.0
```

## 2. 컨테이너 실행

```bash
docker run -d --name blue  -p 8081:8000 ghcr.io/skghco/swdesign-hw2-224807:v0.1.0
docker run -d --name green -p 8082:8000 ghcr.io/skghco/swdesign-hw2-224807:v0.2.0

sudo cp deploy/nginx/seat.conf /etc/nginx/conf.d/seat.conf
echo "server 127.0.0.1:8081;" | sudo tee /etc/nginx/seat-upstream.conf
sudo nginx -t && sudo systemctl restart nginx

curl localhost:8080/health   # {"status":"ok","version":"0.1.0"}
```

기능 깃발(좌석 층 정보, v0.2.0)은 환경 변수로 켠다. 이미지는 다시 빌드하지 않는다.

```bash
# 켜기: 기존 green을 지우고 같은 이미지로 다시 실행
docker rm -f green
docker run -d --name green -p 8082:8000 -e FEATURE_FLOOR=true ghcr.io/skghco/swdesign-hw2-224807:v0.2.0

# 끄기
docker rm -f green
docker run -d --name green -p 8082:8000 -e FEATURE_FLOOR=false ghcr.io/skghco/swdesign-hw2-224807:v0.2.0
```

## 3. 전환

그린의 `/health`를 확인하고, 정상일 때만 nginx 설정을 바꿔 reload한다.

```bash
sudo ./deploy/switch.sh green
```

전환 중 실패 응답 수 측정 (다른 터미널에서 먼저 실행):

```bash
./deploy/measure.sh 20
```

## 4. 되돌리기

```bash
time sudo ./deploy/switch.sh blue
```
