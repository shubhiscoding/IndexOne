import React, { useState, useEffect } from 'react';
import { StatusBar } from 'expo-status-bar';
import { StyleSheet, View, ActivityIndicator } from 'react-native';
import { LoginScreen } from './src/screens/LoginScreen';
import { OtpVerificationScreen } from './src/screens/OtpVerificationScreen';
import { HomeScreen } from './src/screens/HomeScreen';
// import { IndexDetailScreen } from './src/screens/IndexDetailScreen';
// import { PortfolioScreen } from './src/screens/PortfolioScreen';
// import { ProfileScreen } from './src/screens/ProfileScreen';
import { colors } from './src/config/theme';
import { privyService } from './src/services/privy.service';

type Screen = 'login' | 'otp' | 'home' | 'indexDetail' | 'portfolio' | 'profile' | 'create' | 'dashboard';

export default function App() {
  const [currentScreen, setCurrentScreen] = useState<Screen>('login');
  const [isLoading, setIsLoading] = useState(true);
  const [email, setEmail] = useState('');
  const [selectedIndexId, setSelectedIndexId] = useState<string>('');

  useEffect(() => {
    checkAuthStatus();
  }, []);

  const checkAuthStatus = async () => {
    try {
      const isAuthenticated = await privyService.isAuthenticated();
      if (isAuthenticated) {
        setCurrentScreen('home');
      }
    } catch (error) {
      console.error('Error checking auth status:', error);
    } finally {
      setIsLoading(false);
    }
  };

  const handleLoginSuccess = () => {
    setCurrentScreen('home');
  };

  const handleOtpSuccess = () => {
    setCurrentScreen('home');
  };

  const handleBackToLogin = () => {
    setCurrentScreen('login');
  };

  const handleNavigate = (route: string) => {
    switch (route) {
      case 'home':
        setCurrentScreen('home');
        break;
      case 'portfolio':
        setCurrentScreen('portfolio');
        break;
      case 'profile':
        setCurrentScreen('profile');
        break;
      case 'create':
        // TODO: Implement create index screen
        console.log('Create index - coming soon');
        break;
      case 'dashboard':
        // TODO: Implement dashboard screen
        console.log('Dashboard - coming soon');
        break;
    }
  };

  const handleIndexPress = (indexId: string) => {
    setSelectedIndexId(indexId);
    setCurrentScreen('indexDetail');
  };

  const handleLogout = () => {
    setCurrentScreen('login');
  };

  if (isLoading) {
    return (
      <View style={styles.loadingContainer}>
        <ActivityIndicator size="large" color={colors.primary} />
      </View>
    );
  }

  return (
    <View style={styles.container}>
      <StatusBar style="dark" />
      
      {currentScreen === 'login' && (
        <LoginScreen onLoginSuccess={handleLoginSuccess} />
      )}
      
      {currentScreen === 'otp' && (
        <OtpVerificationScreen
          email={email}
          onVerificationSuccess={handleOtpSuccess}
          onBack={handleBackToLogin}
        />
      )}
      
      {currentScreen === 'home' && (
        <HomeScreen
          onIndexPress={handleIndexPress}
          onCreatePress={() => handleNavigate('create')}
        />
      )}


    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: colors.background,
  },
  loadingContainer: {
    flex: 1,
    backgroundColor: colors.background,
    alignItems: 'center',
    justifyContent: 'center',
  },
});
