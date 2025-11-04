import React from 'react';
import {
  TouchableOpacity,
  Text,
  StyleSheet,
  ActivityIndicator,
  View,
  ViewStyle,
  TextStyle,
} from 'react-native';
import { colors, spacing, borderRadius, typography, shadows } from '../config/theme';

interface CustomButtonProps {
  text: string;
  onPress: () => void;
  isLoading?: boolean;
  isOutlined?: boolean;
  isFullWidth?: boolean;
  icon?: React.ReactNode;
  backgroundColor?: string;
  disabled?: boolean;
  style?: ViewStyle;
  textStyle?: TextStyle;
}

export const CustomButton: React.FC<CustomButtonProps> = ({
  text,
  onPress,
  isLoading = false,
  isOutlined = false,
  isFullWidth = true,
  icon,
  backgroundColor,
  disabled = false,
  style,
  textStyle,
}) => {
  const buttonStyle: ViewStyle = {
    ...styles.button,
    ...(isFullWidth && styles.fullWidth),
    ...(isOutlined ? styles.outlined : styles.filled),
    ...(backgroundColor && !isOutlined && { backgroundColor }),
    ...(disabled && styles.disabled),
    ...style,
  };

  const textStyleCombined: TextStyle = {
    ...styles.text,
    ...(isOutlined && styles.outlinedText),
    ...textStyle,
  };

  return (
    <TouchableOpacity
      style={buttonStyle}
      onPress={onPress}
      disabled={disabled || isLoading}
      activeOpacity={0.7}
    >
      {isLoading ? (
        <ActivityIndicator color={isOutlined ? colors.primary : colors.white} size="small" />
      ) : (
        <View style={styles.content}>
          {icon && <View style={styles.iconContainer}>{icon}</View>}
          <Text style={textStyleCombined}>{text}</Text>
        </View>
      )}
    </TouchableOpacity>
  );
};

const styles = StyleSheet.create({
  button: {
    paddingVertical: spacing.m,
    paddingHorizontal: spacing.xl,
    borderRadius: borderRadius.m,
    alignItems: 'center',
    justifyContent: 'center',
    minHeight: 56,
  },
  fullWidth: {
    width: '100%',
  },
  filled: {
    backgroundColor: colors.primary,
    ...shadows.button,
  },
  outlined: {
    backgroundColor: 'transparent',
    borderWidth: 1.5,
    borderColor: colors.primary,
  },
  disabled: {
    opacity: 0.5,
  },
  content: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
  },
  iconContainer: {
    marginRight: spacing.s,
  },
  text: {
    ...typography.button,
    color: colors.white,
  },
  outlinedText: {
    color: colors.primary,
  },
});
