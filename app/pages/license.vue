<template lang="pug">
v-card.license-page-root(
  style="width: 100%; height: 100%;"
  :class="settings.hidden.isAndroid15OrHigher ? 'top-android-15-or-higher' : ''"
)
  //- トップバー
  v-card-actions.license-page-header
    v-btn(
      icon="mdi-arrow-left"
      variant="text"
      @click="handleBack"
    )
    p.header-title 音源・プログラムの利用条件
    v-spacer
    v-btn(
      icon="mdi-share-variant"
      variant="text"
      @click="sharePage"
    )

  //- メインスクロールエリア
  v-card-text.license-page-content
    .content-wrapper
      h1.main-title 音源・プログラムの利用条件
      p.section-p
        | ときえのき／エノキ電気（ENOKI ELECTRONICS）が作った音源とプログラムは、できるだけ自由に使ってもらえるようにしています。基本的には自作発言や偽アカウント（パロディ除く）をしなければ自由に利用することができます。

      section.license-section
        h2.section-title 1. 音源（楽曲・ステムデータ）
        p.section-p
          | ときえのき名義の楽曲・音源・ステムデータは、クレジット表記（「ときえのき」または「エノキ電気」）をしていただければ、動画、ゲーム、配信、その他の作品に自由に組み込んで使えます。事前の連絡や申請、使用料は不要です。
        ul.license-list
          li 改変（リミックス、アレンジ、カット、ループ加工など）も自由です。
          li 商用・非商用を問わず使えます。
          li クレジット表記の場所は、動画の説明欄、ゲームのクレジット画面など、通常の場所で構いません。
          li ただし、音源そのものを自分の作品として再配布・販売すること（素材集としての再配布など）はご遠慮ください。
          li 個別の楽曲ページや配布ファイルに別の条件が書かれている場合は、そちらが優先されます。
          li 二次創作や配信に使っていただいた場合は、可能な限り Twitter（@jikantoki）のDM、もしくは info@enoki.xyz へ送って教えてください。申請や許可取りではなく、見に行きたいというだけのお願いです。
          li もしお金に余裕があり制作物を良いと思っていただけた場合は、ご飯をご馳走していただけると嬉しいです。

      section.license-section
        h2.section-title 2. プログラム
        p.section-p
          | GitHub（jikantoki）で公開しているプログラムは、各リポジトリの LICENSE ファイルの条件に従ってください。
        p.section-p
          strong 著作権・ライセンスの記載がないリポジトリについては、GPL（GNU General Public License）として扱ってください。
          | つまり、改変・再配布は自由ですが、配布する場合はソースコードの公開と、同じGPLでのライセンスが必要です。

      section.license-section
        h2.section-title 3. イラストは対象外です
        v-alert(type="warning" variant="tonal" class="mb-4")
          | イラスト・ジャケット画像・キャラクター絵は、他の方にお願いして制作してもらっているため、このページの使用許可の対象外です。無断での使用・転載・改変はできません。
        p.section-p
          | 楽曲のジャケット画像などを作品に使いたい場合は、個別にご相談ください（info@enoki.xyz）。音源の利用にあたって、ジャケット画像まで一緒に使えるわけではない点にご注意ください。

      section.license-section
        h2.section-title 4. 寄付について
        p.section-p
          | エノキ電気のプロジェクトは、寄付によって維持しています。もし余裕があれば、寄付していただけると嬉しいです。Twitter（@jikantoki）のDM、もしくは info@enoki.xyz 宛に Amazonギフトカードまたは PayPay を送っていただけますと、大変励みになります。

      section.license-section
        h2.section-title 5. その他
        ul.license-list
          li 本ページの条件は、予告なく変更される場合があります。変更前に開始した利用については、開始時点の条件が適用されます。
          li 音源・プログラムの利用によって生じたいかなる損害についても、エノキ電気は責任を負いません。
          li 迷ったら info@enoki.xyz まで気軽に聞いてください。
</template>

<script lang="ts">
import { Share } from '@capacitor/share'
import { Toast } from '@capacitor/toast'
import { useSettingsStore } from '@/stores/settings'
import Setup from '@/js/setup'
import mixins from '@/mixins/mixins'

export default {
  name: 'LicensePage',
  mixins: [mixins],
  data() {
    return {
      settings: useSettingsStore(),
    }
  },
  setup() {
    Setup.setTitle('音源・プログラムの利用条件')
    Setup.setDescription(
      'ときえのき／エノキ電気の音源・プログラムの利用条件です。音源はクレジット表記で動画・ゲーム・配信に自由に使えます。イラストは対象外です。',
    )
  },
  async mounted() {
    this.setTitle('音源・プログラムの利用条件')
    const developerOptions = localStorage.getItem('developerOptions')
    if (developerOptions) {
      const options = JSON.parse(developerOptions)
      if (options.statusBarNotch !== undefined) {
        this.settings.hidden.isAndroid15OrHigher = options.statusBarNotch
      }
    }
  },
  methods: {
    handleBack() {
      if (window.history.length > 1) {
        this.$router.back()
      } else {
        this.$router.push('/')
      }
    },
    async sharePage() {
      try {
        await Share.share({
          title: '音源・プログラムの利用条件 - エノキ電気',
          text: 'ときえのき／エノキ電気の音源・プログラムの利用条件です。',
          url: 'https://enoki.xyz/license/',
          dialogTitle: '共有',
        })
      } catch {
        if (navigator.clipboard) {
          await navigator.clipboard.writeText('https://enoki.xyz/license/')
          await Toast.show({ text: 'URLをコピーしました' })
        }
      }
    },
  },
}
</script>

<style lang="scss" scoped>
.license-page-root {
  display: flex;
  flex-direction: column;
  height: 100%;
  height: 100dvh;
  position: relative;
  overflow: hidden;

  .license-page-header {
    position: absolute;
    top: 0;
    left: 0;
    right: 0;
    height: 56px;
    padding: 0 12px;
    border-bottom: 1px solid rgba(var(--v-theme-on-surface), 0.08);
    background-color: rgba(var(--v-theme-surface), 0.6);
    backdrop-filter: blur(6px);
    z-index: 20;
    flex-shrink: 0;

    .header-title {
      font-size: 1.15em;
      font-weight: 800;
      margin: 0 0 0 8px;
      color: rgb(var(--v-theme-on-surface));
    }
  }

  .license-page-content {
    flex: 1;
    height: 100%;
    overflow-y: auto;
    padding: 64px 16px 80px;
    -webkit-overflow-scrolling: touch;
    scroll-behavior: smooth;

    .content-wrapper {
      max-width: 900px;
      margin: 0 auto;
    }

    .main-title {
      font-size: 1.6em;
      font-weight: 800;
      margin-bottom: 16px;
    }

    .license-section {
      margin-top: 32px;
    }

    .section-title {
      font-size: 1.25em;
      font-weight: 800;
      margin-bottom: 12px;
    }

    .section-p {
      line-height: 1.8;
      margin-bottom: 12px;
    }

    .license-list {
      line-height: 1.8;
      padding-left: 1.4em;

      li {
        margin-bottom: 6px;
      }
    }
  }
}

.top-android-15-or-higher {
  height: calc(100vh - 40px - 16px) !important;
  height: calc(100dvh - 40px - 16px) !important;
}
</style>
