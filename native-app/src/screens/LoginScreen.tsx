import React, { useState } from 'react';
import {
  View,
  Text,
  StyleSheet,
  SafeAreaView,
  ScrollView,
  KeyboardAvoidingView,
  Platform,
  Alert,
} from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { Ionicons } from '@expo/vector-icons';
import { CustomButton } from '../components/CustomButton';
import { CustomTextInput } from '../components/CustomTextInput';
import { colors, spacing, borderRadius, typography } from '../config/theme';
import { privyService } from '../services/privy.service';

interface LoginScreenProps {
  onLoginSuccess: () => void;
}

export const LoginScreen: React.FC<LoginScreenProps> = ({ onLoginSuccess }) => {
  const [email, setEmail] = useState('');
  const [isLoading, setIsLoading] = useState(false);
  const [errorMessage, setErrorMessage] = useState('');

  const validateEmail = (email: string): boolean => {
    return email.trim().length > 0 && email.includes('@');
  };

  const handleSendOtp = async () => {
    // Validate email
    if (!validateEmail(email)) {
      setErrorMessage('Please enter a valid email address');
      return;
    }

    setIsLoading(true);
    setErrorMessage('');

    try {
      const result = await privyService.sendEmailCode(email);

      if (result.success) {
        // Navigate to OTP verification screen
        // For now, we'll show an alert
        Alert.alert(
          'OTP Sent',
          'Please check your email for the verification code.',
          [
            {
              text: 'OK',
              onPress: () => {
                // TODO: Navigate to OTP verification screen
                console.log('Navigate to OTP screen');
              },
            },
          ]
        );
      } else {
        setErrorMessage(result.error || 'Failed to send OTP. Please try again.');
      }
    } catch (error: any) {
      setErrorMessage(error.message || 'An error occurred. Please try again.');
    } finally {
      setIsLoading(false);
    }
  };

  const handleTwitterLogin = () => {
    // TODO: Implement Twitter login
    Alert.alert('Coming Soon', 'Twitter login will be available soon!');
  };

  return (
    <SafeAreaView style={styles.container}>
      <KeyboardAvoidingView
        behavior={Platform.OS === 'ios' ? 'padding' : 'height'}
        style={styles.keyboardView}
      >
        <ScrollView
          contentContainerStyle={styles.scrollContent}
          showsVerticalScrollIndicator={false}
        >
          {/* Logo/Icon */}
          <View style={styles.logoContainer}>
            <LinearGradient
              colors={[colors.primary, colors.secondary]}
              start={{ x: 0, y: 0 }}
              end={{ x: 1, y: 1 }}
              style={styles.logoGradient}
            >
              <Ionicons name="wallet" size={60} color={colors.white} />
            </LinearGradient>
          </View>

          {/* Title */}
          <Text style={styles.title}>Welcome to IndexOne</Text>

          {/* Subtitle */}
          <Text style={styles.subtitle}>
            Invest in crypto indexes with ease.{'\n'}
            Your secure wallet will be created automatically.
          </Text>

          {/* Features */}
          <View style={styles.featuresContainer}>
            <FeatureItem
              icon="shield-checkmark"
              title="Secure Wallet"
              description="Your wallet is created and managed securely"
            />
            <FeatureItem
              icon="trending-up"
              title="Easy Investing"
              description="Invest in diversified crypto indexes"
            />
            <FeatureItem
              icon="wallet"
              title="Earn Commissions"
              description="Create indexes and earn 1% on investments"
            />
          </View>

          {/* Email Input */}
          <CustomTextInput
            label="Email Address"
            placeholder="Enter your email"
            value={email}
            onChangeText={(text) => {
              setEmail(text);
              setErrorMessage('');
            }}
            keyboardType="email-address"
            autoCapitalize="none"
            autoCorrect={false}
            error={errorMessage}
            icon={<Ionicons name="mail-outline" size={20} color={colors.textSecondary} />}
            editable={!isLoading}
          />

          {/* Send OTP Button */}
          <CustomButton
            text="Send OTP"
            onPress={handleSendOtp}
            isLoading={isLoading}
            icon={<Ionicons name="send" size={20} color={colors.white} />}
          />

          {/* Divider */}
          <View style={styles.dividerContainer}>
            <View style={styles.divider} />
            <Text style={styles.dividerText}>OR</Text>
            <View style={styles.divider} />
          </View>

          {/* Twitter Login Button */}
          <CustomButton
            text="Continue with X (Twitter)"
            onPress={handleTwitterLogin}
            isOutlined
            icon={<Ionicons name="logo-twitter" size={20} color={colors.primary} />}
          />

          {/* Privacy Notice */}
          <Text style={styles.privacyText}>
            By signing in, you agree to our Terms of Service and Privacy Policy
          </Text>
        </ScrollView>
      </KeyboardAvoidingView>
    </SafeAreaView>
  );
};

interface FeatureItemProps {
  icon: keyof typeof Ionicons.glyphMap;
  title: string;
  description: string;
}

const FeatureItem: React.FC<FeatureItemProps> = ({ icon, title, description }) => {
  return (
    <View style={styles.featureItem}>
      <View style={styles.featureIconContainer}>
        <Ionicons name={icon} size={24} color={colors.primary} />
      </View>
      <View style={styles.featureTextContainer}>
        <Text style={styles.featureTitle}>{title}</Text>
        <Text style={styles.featureDescription}>{description}</Text>
      </View>
    </View>
  );
};

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: colors.background,
  },
  keyboardView: {
    flex: 1,
  },
  scrollContent: {
    flexGrow: 1,
    padding: spacing.l,
    justifyContent: 'center',
  },
  logoContainer: {
    alignItems: 'center',
    marginBottom: spacing.xl,
  },
  logoGradient: {
    width: 120,
    height: 120,
    borderRadius: 60,
    alignItems: 'center',
    justifyContent: 'center',
  },
  title: {
    ...typography.headingLarge,
    textAlign: 'center',
    marginBottom: spacing.m,
  },
  subtitle: {
    ...typography.bodyLarge,
    color: colors.textSecondary,
    textAlign: 'center',
    marginBottom: spacing.xl,
  },
  featuresContainer: {
    marginBottom: spacing.xl,
  },
  featureItem: {
    flexDirection: 'row',
    alignItems: 'center',
    marginBottom: spacing.m,
  },
  featureIconContainer: {
    width: 48,
    height: 48,
    borderRadius: borderRadius.m,
    backgroundColor: colors.primary + '1A', // 10% opacity
    alignItems: 'center',
    justifyContent: 'center',
  },
  featureTextContainer: {
    flex: 1,
    marginLeft: spacing.m,
  },
  featureTitle: {
    ...typography.bodyLarge,
    fontWeight: '600',
    marginBottom: 2,
  },
  featureDescription: {
    ...typography.bodySmall,
    color: colors.textSecondary,
  },
  dividerContainer: {
    flexDirection: 'row',
    alignItems: 'center',
    marginVertical: spacing.l,
  },
  divider: {
    flex: 1,
    height: 1,
    backgroundColor: colors.divider,
  },
  dividerText: {
    ...typography.bodyMedium,
    marginHorizontal: spacing.m,
    color: colors.textSecondary,
  },
  privacyText: {
    ...typography.bodySmall,
    color: colors.textTertiary,
    textAlign: 'center',
    marginTop: spacing.l,
  },
});
