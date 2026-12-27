import type { ComponentProps } from 'react'

const styles = {
  primary: 'bg-brand-dark text-white hover:bg-brand-dark/90',
  secondary: 'border border-gray-300 bg-white text-gray-900 hover:bg-gray-100',
  danger: 'border border-red-300 bg-white text-red-700 hover:bg-red-50',
  quietDanger: 'text-gray-600 hover:bg-red-50 hover:text-red-700',
}

type Props = ComponentProps<'button'> & { variant?: keyof typeof styles }

function Button({ variant = 'secondary', type = 'button', className = '', ...props }: Props) {
  return (
    <button
      type={type}
      className={`cursor-pointer rounded-lg px-4 py-2 text-sm font-semibold focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-brand disabled:cursor-wait disabled:opacity-60 ${styles[variant]} ${className}`}
      {...props}
    />
  )
}

export default Button
