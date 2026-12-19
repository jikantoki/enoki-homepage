<template lang="pug">
.bottom-nav-container
  .store-bottom-nav
    .nav-buttons
      //- 1. ホーム
      .nav-btn(
        :class="{ active: isHomeActive }"
        v-ripple
        @click="goTo('/')"
      )
        v-icon {{ isHomeActive ? 'mdi-home' : 'mdi-home-outline' }}
        span ホーム

      //- 2. ソフトウェア
      .nav-btn(
        :class="{ active: isSoftwareActive }"
        v-ripple
        @click="goTo('/apps')"
      )
        v-icon mdi-apps
        span ソフトウェア

      //- 3. 音楽
      .nav-btn(
        :class="{ active: isMusicActive }"
        v-ripple
        @click="goTo('/music')"
      )
        v-icon mdi-music
        span 音楽

      //- 4. プロフィール
      .nav-btn(
        :class="{ active: isProfileActive }"
        v-ripple
        @click="goTo('/profile')"
      )
        v-icon {{ isProfileActive ? 'mdi-account-circle' : 'mdi-account-circle-outline' }}
        span プロフィール

      //- 5. その他
      .nav-btn(
        :class="{ active: optionsDialog }"
        v-ripple
        @click="optionsDialog = true"
      )
        v-icon mdi-dots-horizontal
        span その他

    .bottom-android-15-or-higher(v-if="settings.hidden.isAndroid15OrHigher")

  //- ================= その他 / ようこそダイアログ =================
  v-dialog.options-dialog(
    v-model="optionsDialog"
    :fullscreen="isMobile"
    :transition="isMobile ? 'dialog-bottom-transition' : 'dialog-transition'"
    :max-width="isMobile ? undefined : 500"
    :width="isMobile ? '100%' : '90%'"
    scrollable
    style="backdrop-filter: blur(6px);"
  )
    v-card.options-dialog-card(:class="{ 'is-pc': !isMobile }")
      .top-android-15-or-higher(v-if="settings.hidden.isAndroid15OrHigher && isMobile")
      v-card-actions.dialog-header
        p.ml-4.dialog-title(class="headline font-weight-bold" style="font-size: 1.25em") ようこそ
        v-spacer
        v-btn.dialog-close-btn(
          icon="mdi-close"
          variant="text"
          density="comfortable"
          @click="optionsDialog = false"
        )
      v-card-text.dialog-content
        .account-details(
          style="display: flex; flex-direction: column; align-items: center; gap: 0.6em; margin-bottom: 1.2em;"
        )
          .account-img
            img(
              :src="isAdmin && myProfile.icon ? myProfile.icon : '/icon.png'"
              style="height: 7.5em; width: 7.5em; border-radius: 9999px; object-fit: cover;"
              onerror="this.src='/account_default.jpg'"
            )
          .account-info(style="text-align: center;")
            p(style="font-size: 1.2em; font-weight: bold; margin: 0; padding: 0;") {{ isAdmin && myProfile.name ? myProfile.name : 'エノキ電気' }}
            p.text-caption.text-medium-emphasis(style="margin: 0; padding: 0;") {{ isAdmin ? (myProfile.userId ? `@${myProfile.userId}` : '管理者') : 'ENOKI ELECTRONICS' }}
            v-chip.mt-1(
              v-if="isAdmin"
              size="x-small"
              color="primary"
              variant="flat"
            ) 管理者ログイン中

        v-list.options-list
          v-list-item.item(@click="goTo('/')")
            .icon-and-text
              v-icon mdi-home-outline
              v-list-item-title ホーム
          v-list-item.item(@click="goTo('/qrcode')")
            .icon-and-text
              v-icon mdi-qrcode-scan
              v-list-item-title QRコードで探す
          v-list-item.item(@click="goTo('/download')")
            .icon-and-text
              v-icon mdi-download-box-outline
              v-list-item-title ダウンロード
          v-list-item.item(@click="a('https://blog.caramelos.xyz')")
            .icon-and-text
              v-icon mdi-wordpress
              v-list-item-title ブログ
          v-list-item.item(@click="goTo('/profile')")
            .icon-and-text
              v-icon mdi-account-circle-outline
              v-list-item-title プロフィール
          v-list-item.item(@click="goTo('/sponsors')")
            .icon-and-text
              v-icon mdi-handshake-outline
              v-list-item-title スポンサー・友人
          v-list-item.item(@click="goTo('/terms')")
            .icon-and-text
              v-icon mdi-file-document-outline
              v-list-item-title 利用規約
          v-list-item.item(@click="goTo('/privacy')")
            .icon-and-text
              v-icon mdi-shield-lock-outline
              v-list-item-title プライバシーポリシー
          v-list-item.item(@click="goTo('/license')")
            .icon-and-text
              v-icon mdi-scale-balance
              v-list-item-title ライセンス
          v-list-item.item(
            v-if="isAdmin"
            @click="goTo('/admin/manage')"
            style="background: rgba(var(--v-theme-primary), 0.08); border-radius: 8px;"
          )
            .icon-and-text
              v-icon(color="primary") mdi-format-list-checks
              v-list-item-title.font-weight-bold(style="color: rgb(var(--v-theme-primary));") コンテンツ管理 (編集・削除)
          v-list-item.item(
            v-if="isAdmin"
            @click="goTo('/admin/register')"
            style="background: rgba(var(--v-theme-primary), 0.04); border-radius: 8px; margin-top: 4px;"
          )
            .icon-and-text
              v-icon(color="primary") mdi-shield-plus-outline
              v-list-item-title.font-weight-bold(style="color: rgb(var(--v-theme-primary));") アプリ・音楽を登録
          v-list-item.item(
            v-if="isAdmin"
            @click="logoutDialog = true"
            style="background: rgba(var(--v-theme-error), 0.08); border-radius: 8px; margin-top: 4px;"
          )
            .icon-and-text
              v-icon(color="error") mdi-logout
              v-list-item-title.font-weight-bold(style="color: rgb(var(--v-theme-error));") 管理者ログアウト
          v-list-item.item(@click="goTo('/settings')")
            .icon-and-text
              v-icon mdi-cog
              v-list-item-title 設定
          v-list-item.item(@click="shareSite")
            .icon-and-text
              v-icon mdi-share-variant
              v-list-item-title シェア

  //- ================= ログアウト確認ダイアログ =================
  v-dialog(v-model="logoutDialog" max-width="400")
    v-card(style="border-radius: 16px;")
      v-card-title(class="headline font-weight-bold") 管理者ログアウトしますか？
      v-card-text ログアウトすると管理者セッションが解除され、ゲスト状態に戻ります。
      v-card-actions
        v-spacer
        v-btn(
          variant="text"
          @click="logoutDialog = false"
        ) キャンセル
        v-btn(
          variant="flat"
          color="error"
          append-icon="mdi-logout"
          :loading="loggingOut"
          @click="logout"
        ) ログアウト
</template>

<script lang="ts">
import { Share } from '@capacitor/share'
import { Toast } from '@capacitor/toast'
import { useSettingsStore } from '@/stores/settings'
import { useAppStore } from '@/stores/app'
import { useMusicStore } from '@/stores/music'
import { useMyProfileStore } from '@/stores/myProfile'
import { useNavigationStore } from '@/stores/navigation'
import { logoutAccountFromPHP } from '@/js/contentApi'
import mixins from '~/mixins/mixins'

export default {
  mixins: [mixins],
  name: 'BottomNav',
  props: {
    // 外部からその他ダイアログを開くための制御用
    modelValue: {
      type: Boolean,
      default: false,
    },
  },
  emits: ['update:modelValue', 'tabClick'],
  data() {
    return {
      settings: useSettingsStore(),
      appStore: useAppStore(),
      musicStore: useMusicStore(),
      myProfile: useMyProfileStore(),
      navStore: useNavigationStore(),
      logoutDialog: false,
      loggingOut: false,
    }
  },
  watch: {
    modelValue(val) {
      this.navStore.optionsDialog = val
    },
  },
  computed: {
    optionsDialog: {
      get(): boolean {
        return this.navStore.optionsDialog || this.modelValue
      },
      set(val: boolean) {
        this.navStore.optionsDialog = val
        this.$emit('update:modelValue', val)
      },
    },
    isAdmin(): boolean {
      return Boolean(
        this.myProfile.isAdmin ||
          this.myProfile.role === 'admin' ||
          (!this.myProfile.guest && this.myProfile.canRegisterApp),
      )
    },
    isMobile(): boolean {
      // 画面幅が600px未満（スマホ縦画面など）の場合は全画面ダイアログ
      return Boolean(this.$vuetify?.display?.xs)
    },
    currentPath(): string {
      return this.$route.path
    },
    isHomeActive(): boolean {
      return this.currentPath === '/'
    },
    isSoftwareActive(): boolean {
      return this.currentPath.startsWith('/apps')
    },
    isMusicActive(): boolean {
      return this.currentPath.startsWith('/music')
    },
    isProfileActive(): boolean {
      return (
        this.currentPath.startsWith('/profile') ||
        this.currentPath.startsWith('/about')
      )
    },
  },
  methods: {
    isSamePage(targetPath: string): boolean {
      const normalize = (p: string) => (p || '').replace(/\/+$/, '') || '/'
      const current = normalize(this.currentPath)
      const target = normalize(targetPath)

      // プロフィールとaboutは同一画面として扱う
      if (target === '/profile') {
        return current === '/profile' || current === '/about'
      }

      return current === target
    },
    scrollToTop() {
      if (typeof window === 'undefined') return

      // 1. window / document
      try {
        window.scrollTo({ top: 0, behavior: 'smooth' })
      } catch {
        window.scrollTo(0, 0)
      }
      if (document.documentElement) {
        try {
          document.documentElement.scrollTo({ top: 0, behavior: 'smooth' })
        } catch {
          document.documentElement.scrollTop = 0
        }
      }
      if (document.body) {
        try {
          document.body.scrollTo({ top: 0, behavior: 'smooth' })
        } catch {
          document.body.scrollTop = 0
        }
      }

      // 2. 代表的なアプリ内スクロールコンテナ
      const selectors = [
        '.home-scroll-container',
        '.store-scroll-content',
        '.profile-page-content',
        '.about-page-content',
        '.detail-scroll-content',
        '.music-scroll-content',
        '.download-page-content',
        '.terms-page-content',
        '.privacy-page-content',
        '.sponsors-page-content',
        '.notfound-page-content',
        '.v-card-text',
        'main',
      ]

      const containers = document.querySelectorAll<HTMLElement>(
        selectors.join(','),
      )
      containers.forEach((el) => {
        if (el && el.scrollTop > 0) {
          try {
            el.scrollTo({ top: 0, behavior: 'smooth' })
          } catch {
            el.scrollTop = 0
          }
        }
      })

      // 3. 画面内でスクロールされている任意の要素もすべてトップへ
      const allElements = document.querySelectorAll<HTMLElement>('*')
      allElements.forEach((el) => {
        if (el && el.scrollTop > 0) {
          try {
            el.scrollTo({ top: 0, behavior: 'smooth' })
          } catch {
            el.scrollTop = 0
          }
        }
      })
    },
    goTo(path: string) {
      this.optionsDialog = false
      this.$emit('tabClick', path)
      if (this.isSamePage(path)) {
        // 同じページの場合、トップへスクロール
        this.scrollToTop()
      } else {
        this.$router.push(path)
      }
    },
    async shareSite() {
      try {
        await Share.share({
          url: 'https://enoki.xyz?openExternalBrowser=1',
          title: 'エノキ電気 公式ホームページ',
        })
      } catch {
        if (navigator.clipboard) {
          await navigator.clipboard.writeText('https://enoki.xyz')
          await Toast.show({ text: 'URLをコピーしました' })
        }
      }
    },
    async logout() {
      this.loggingOut = true
      try {
        await logoutAccountFromPHP()
        Toast.show({ text: '管理者からログアウトしました' })
      } catch (error) {
        console.error('Logout error:', error)
        Toast.show({ text: 'ログアウトしました' })
      } finally {
        this.loggingOut = false
        this.logoutDialog = false
        this.optionsDialog = false
        if (this.currentPath.startsWith('/admin')) {
          this.$router.push('/')
        }
      }
    },
    reloadMockData() {
      this.appStore.loadMockData(true)
      Toast.show({ text: '100件のアプリモックデータを再読み込みしました' })
      this.optionsDialog = false
    },
    reloadMusicData() {
      this.musicStore.loadMockData(true)
      Toast.show({ text: '60曲の音楽モックデータを再読み込みしました' })
      this.optionsDialog = false
    },
  },
}
</script>

<style lang="scss" scoped>
.store-bottom-nav {
  position: fixed;
  bottom: 0;
  left: 0;
  right: 0;
  background-color: rgba(var(--v-theme-surface), 0.4);
  border-top: 1px solid rgba(var(--v-theme-on-surface), 0.08);
  z-index: 40;
  backdrop-filter: blur(4px);

  .nav-buttons {
    display: flex;
    justify-content: space-around;
    align-items: center;
    height: 56px;
    max-width: 600px;
    margin: 0 auto;

    .nav-btn {
      flex: 1;
      height: 100%;
      display: flex;
      flex-direction: column;
      align-items: center;
      justify-content: center;
      cursor: pointer;
      user-select: none;
      color: rgba(var(--v-theme-on-surface), 0.65);
      transition: color 0.15s ease;
      font-size: 11px;
      font-weight: 600;
      gap: 3px;

      .v-icon {
        font-size: 22px;
      }

      &.active {
        color: rgb(var(--v-theme-primary));
        font-weight: 800;

        .v-icon {
          transform: scale(1.08);
        }
      }
    }
  }

  .bottom-android-15-or-higher {
    height: 16px;
    background-color: rgb(var(--v-theme-surface));
  }
}

.options-dialog-card {
  width: 100%;
  max-width: 500px;
  margin: 0 auto;
  display: flex;
  flex-direction: column;
  background-color: rgba(var(--v-theme-surface), 0.4);

  &.is-pc {
    border-radius: 24px !important;
    max-height: 85vh;
    max-height: 85dvh;
    box-shadow: 0 16px 40px rgba(0, 0, 0, 0.25) !important;
    border: 1px solid rgba(var(--v-theme-on-surface), 0.08);

    .dialog-header {
      padding: 16px 16px 8px 24px;
      flex-shrink: 0;
    }

    .dialog-content {
      padding: 8px 20px 24px 20px;
      overflow-y: auto;
    }
  }

  &:not(.is-pc) {
    min-height: 100vh;
    min-height: 100dvh;
    height: 100%;
    height: 100dvh;
    border-radius: 0 !important;

    .dialog-header {
      padding: 8px 8px 8px 16px;
      flex-shrink: 0;
    }

    .dialog-content {
      padding: 8px 16px 24px 16px;
      overflow-y: auto;
    }
  }
}

.options-list {
  background: transparent;

  .item {
    cursor: pointer;
    border-radius: 12px !important;
    padding: 0.5em 0.8em;
    margin-bottom: 4px;
    transition: background-color 0.15s ease;

    &:hover {
      background-color: rgba(var(--v-theme-on-surface), 0.06);
    }

    .icon-and-text {
      display: flex;
      align-items: center;
      gap: 14px;
      font-size: 14px;
    }
  }
}
</style>
