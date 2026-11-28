<script setup lang="ts">
import { onLaunch } from '@dcloudio/uni-app'
onLaunch(() => {
  console.log('CodePath uni-mp launch')
})
</script>

<style>
page {
  background: #f4f7f5;
  color: #1a2e28;
  font-size: 28rpx;
  line-height: 1.5;
}
.card {
  background: #fff;
  border-radius: 16rpx;
  padding: 24rpx;
  margin: 20rpx 24rpx;
  box-shadow: 0 2rpx 12rpx rgba(18, 53, 44, 0.06);
}
.muted { color: #6b7c75; font-size: 24rpx; }
.err { color: #b42318; font-size: 26rpx; }
.btn {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  background: #2f6f5e;
  color: #fff;
  border-radius: 12rpx;
  padding: 16rpx 28rpx;
  font-size: 28rpx;
  border: none;
}
.btn.ghost {
  background: transparent;
  color: #2f6f5e;
  border: 1px solid #2f6f5e;
}
.input {
  width: 100%;
  box-sizing: border-box;
  border: 1px solid #d5ddd9;
  border-radius: 12rpx;
  padding: 16rpx 20rpx;
  margin-bottom: 16rpx;
  background: #fff;
}
.page-pad { padding: 8rpx 0 40rpx; }
.title { font-size: 40rpx; font-weight: 700; margin: 24rpx 24rpx 8rpx; }
</style>
