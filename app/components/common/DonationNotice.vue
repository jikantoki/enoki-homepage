<template lang="pug">
//- エノキ電気への寄付のお願い
//- variant="dark": /apps・/music のヒーロー（暗い背景）内に埋め込む用
//- variant="card": プロフィールページなど通常背景用
.donation-notice(
  :class="`variant-${variant}`"
  @click.stop="stopPropagationOnly"
  @keydown.stop="stopPropagationOnly"
)
  .donation-main
    v-icon.donation-heart(size="16" color="#f472b6") mdi-hand-heart
    p.donation-lead エノキ電気は寄付でプロジェクトを維持しています。あなたからの寄付を喜んで受け取ります
    button.donation-toggle(
      type="button"
      :aria-expanded="expanded ? 'true' : 'false'"
      @click.stop="expanded = !expanded"
    )
      span {{ expanded ? '閉じる' : '詳細' }}
      v-icon(size="14") {{ expanded ? 'mdi-chevron-up' : 'mdi-chevron-down' }}
  v-expand-transition
    .donation-detail(v-show="expanded")
      p.donation-detail-text
        | Twitter（
        a.donation-link(
          href="https://twitter.com/jikantoki"
          @click.prevent.stop="openURL('https://twitter.com/jikantoki')"
        ) @jikantoki
        | ）のDM、もしくは
        a.donation-link(
          href="mailto:info@enoki.xyz"
          @click.prevent.stop="openURL('mailto:info@enoki.xyz')"
        ) info@enoki.xyz
        | でPayPayまたはAmazonギフトカードなどを頂けるととても嬉しいです
</template>

<script lang="ts">
import { Browser } from '@capacitor/browser'

export default {
  name: 'DonationNotice',
  props: {
    variant: {
      type: String as () => 'dark' | 'card',
      default: 'card',
    },
    defaultExpanded: {
      type: Boolean,
      default: false,
    },
  },
  data() {
    return {
      expanded: this.defaultExpanded,
    }
  },
  methods: {
    /** 親（ヒーローカード）のクリック遷移を発火させないためのダミーハンドラ */
    stopPropagationOnly() {},
    async openURL(url: string) {
      if (url.startsWith('mailto:')) {
        window.location.href = url
        return
      }
      try {
        await Browser.open({ url })
      } catch {
        window.open(url, '_blank')
      }
    },
  },
}
</script>

<style lang="scss" scoped>
.donation-notice {
  border-radius: 12px;
  padding: 8px 12px;
  cursor: default;
  text-align: left;

  .donation-main {
    display: flex;
    align-items: center;
    gap: 8px;
  }

  .donation-heart {
    flex-shrink: 0;
  }

  .donation-lead {
    flex: 1;
    min-width: 0;
    margin: 0;
    font-size: 0.8rem;
    font-weight: 700;
    line-height: 1.5;
  }

  .donation-toggle {
    flex-shrink: 0;
    display: inline-flex;
    align-items: center;
    gap: 2px;
    padding: 3px 10px;
    border-radius: 9999px;
    font-size: 0.72rem;
    font-weight: 700;
    cursor: pointer;
    transition: background 0.2s ease;
  }

  .donation-detail-text {
    margin: 8px 0 2px 24px;
    font-size: 0.78rem;
    line-height: 1.7;
  }

  .donation-link {
    font-weight: 700;
    text-decoration: underline;
    cursor: pointer;
    margin: 0 2px;
  }

  // ヒーロー（暗い背景）用
  &.variant-dark {
    background: rgba(244, 114, 182, 0.12);
    border: 1px solid rgba(244, 114, 182, 0.35);
    backdrop-filter: blur(6px);
    color: #ffffff;

    .donation-lead {
      text-shadow: 0 1px 4px rgba(0, 0, 0, 0.5);
    }
    .donation-toggle {
      background: rgba(255, 255, 255, 0.14);
      border: 1px solid rgba(255, 255, 255, 0.25);
      color: #ffffff;
      &:hover {
        background: rgba(255, 255, 255, 0.24);
      }
    }
    .donation-detail-text {
      color: rgba(255, 255, 255, 0.9);
    }
    .donation-link {
      color: #f9a8d4;
    }
  }

  // 通常カード用
  &.variant-card {
    background: rgba(236, 72, 153, 0.08);
    border: 1px solid rgba(236, 72, 153, 0.3);
    padding: 12px 14px;

    .donation-lead {
      font-size: 0.9rem;
    }
    .donation-toggle {
      background: rgba(236, 72, 153, 0.12);
      border: 1px solid rgba(236, 72, 153, 0.35);
      color: #db2777;
      &:hover {
        background: rgba(236, 72, 153, 0.2);
      }
    }
    .donation-detail-text {
      font-size: 0.85rem;
      opacity: 0.9;
    }
    .donation-link {
      color: #db2777;
    }
  }
}

@media (max-width: 680px) {
  .donation-notice {
    .donation-lead {
      font-size: 0.74rem;
    }
    .donation-detail-text {
      margin-left: 0;
    }
  }
}
</style>
