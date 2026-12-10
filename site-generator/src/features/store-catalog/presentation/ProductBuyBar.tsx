'use client';

import { arabicDigits } from '../domain/format';
import { MinusIcon, PlusIcon } from './icons';
import styles from './ProductDetail.module.css';

type Props = {
  quantity: number;
  total: string;
  onMinus: () => void;
  onPlus: () => void;
  onAdd: () => void;
};

/** The pinned buy bar: a square stepper on one side, one accent action on the other. */
export function ProductBuyBar({ quantity, total, onMinus, onPlus, onAdd }: Props) {
  return (
    <div className={styles.buyBar}>
      <div className={styles.buyBarInner}>
        <div className={styles.stepper} dir="ltr">
          <button type="button" className={styles.stepButton} onClick={onMinus} disabled={quantity <= 1} aria-label="أنقص الكمية">
            <MinusIcon />
          </button>
          <span className={styles.stepValue}>{arabicDigits(String(quantity))}</span>
          <button type="button" className={styles.stepButton} onClick={onPlus} aria-label="زد الكمية">
            <PlusIcon />
          </button>
        </div>
        <button type="button" className={styles.addButton} onClick={onAdd}>
          أضف للسلة — {total}
        </button>
      </div>
    </div>
  );
}
