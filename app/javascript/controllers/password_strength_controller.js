import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["password", "strengthFill", "reqLength", "reqUpper", "reqNumber", "reqSpecial", "confirmPassword", "matchMessage"];

  checkStrength() {
    const password = this.passwordTarget.value;
    const checks = this.validatePassword(password);
    const score = Object.values(checks).filter(Boolean).length;

    this.updateRequirements(checks);
    this.updateStrengthBar(password, score);
    this.checkMatch(); // Check match when password changes
  }

  validatePassword(password) {
    return {
      length: password.length >= 8,
      upper: /[A-Z]/.test(password),
      number: /\d/.test(password),
      special: /[^A-Za-z0-9]/.test(password)
    };
  }

  updateRequirements(checks) {
    const reqMap = {
      length: this.reqLengthTarget,
      upper: this.reqUpperTarget,
      number: this.reqNumberTarget,
      special: this.reqSpecialTarget
    };

    Object.entries(checks).forEach(([key, passed]) => {
      const element = reqMap[key];
      if (element) {
        element.textContent = passed ? '✓' : '○';
        element.className = 'check' + (passed ? ' done' : '');
      }
    });
  }

  updateStrengthBar(password, score) {
    const fill = this.strengthFillTarget;
    fill.className = 'fill';

    if (password.length === 0) {
      fill.style.width = '0%';
      return;
    }

    if (score <= 1) {
      fill.classList.add('weak');
    } else if (score === 2) {
      fill.classList.add('fair');
    } else if (score === 3) {
      fill.classList.add('good');
    } else {
      fill.classList.add('strong');
    }
  }

  checkMatch() {
    const password = this.passwordTarget.value;
    const confirm = this.confirmPasswordTarget?.value || '';

    if (!this.matchMessageTarget) return;

    if (confirm.length === 0) {
      this.matchMessageTarget.textContent = '';
      this.matchMessageTarget.className = 'validation-message';
      return;
    }

    if (password === confirm) {
      this.matchMessageTarget.textContent = '✓ Passwords match';
      this.matchMessageTarget.className = 'validation-message success';
    } else {
      this.matchMessageTarget.textContent = '✗ Passwords do not match';
      this.matchMessageTarget.className = 'validation-message error';
    }
  }

  // This can be called from the confirm password field
  checkMatchOnConfirm() {
    this.checkMatch();
  }
}