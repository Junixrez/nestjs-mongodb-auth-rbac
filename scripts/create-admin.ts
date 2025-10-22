import * as mongoose from 'mongoose';
import * as bcrypt from 'bcrypt';
import * as dotenv from 'dotenv';

// Load environment variables
dotenv.config();

const MONGODB_URI = process.env.MONGODB_URI;
const DATABASE_NAME = process.env.DATABASE_NAME || 'nest-lab2';

// User Schema (simplified version matching the main schema)
const userSchema = new mongoose.Schema(
  {
    firstName: { type: String, required: true },
    lastName: { type: String, required: true },
    email: { type: String, required: true, unique: true, lowercase: true },
    password: { type: String, required: true },
    role: {
      type: String,
      enum: ['admin', 'moderator', 'user'],
      default: 'user',
    },
    isActive: { type: Boolean, default: true },
  },
  { timestamps: true },
);

const User = mongoose.model('User', userSchema);

async function createAdminUser() {
  try {
    // Connect to MongoDB
    console.log('Connecting to MongoDB...');
    await mongoose.connect(MONGODB_URI!, {
      dbName: DATABASE_NAME,
    });
    console.log('Connected to MongoDB successfully!');

    // Check if admin already exists
    const existingAdmin = await User.findOne({ email: 'admin@example.com' });

    if (existingAdmin) {
      console.log('Admin user already exists with email: admin@example.com');
      console.log(
        'To reset, delete the user from MongoDB and run this script again.',
      );
      process.exit(0);
    }

    // Hash password
    const hashedPassword = await bcrypt.hash('admin123', 10);

    // Create admin user
    const adminUser = new User({
      firstName: 'Admin',
      lastName: 'User',
      email: 'admin@example.com',
      password: hashedPassword,
      role: 'admin',
      isActive: true,
    });

    await adminUser.save();

    console.log('\n✅ Admin user created successfully!');
    console.log('\n📧 Email: admin@example.com');
    console.log('🔑 Password: admin123');
    console.log('\n⚠️  Please change the password after first login!\n');

    // Create a moderator user as well
    const hashedModPassword = await bcrypt.hash('moderator123', 10);
    const moderatorUser = new User({
      firstName: 'Moderator',
      lastName: 'User',
      email: 'moderator@example.com',
      password: hashedModPassword,
      role: 'moderator',
      isActive: true,
    });

    await moderatorUser.save();
    console.log('✅ Moderator user created successfully!');
    console.log('\n📧 Email: moderator@example.com');
    console.log('🔑 Password: moderator123\n');

    // Create a regular user as well
    const hashedUserPassword = await bcrypt.hash('user123', 10);
    const regularUser = new User({
      firstName: 'Regular',
      lastName: 'User',
      email: 'user@example.com',
      password: hashedUserPassword,
      role: 'user',
      isActive: true,
    });

    await regularUser.save();
    console.log('✅ Regular user created successfully!');
    console.log('\n📧 Email: user@example.com');
    console.log('🔑 Password: user123\n');

    console.log('🎉 Seed data created successfully!\n');
  } catch (error) {
    console.error('❌ Error creating admin user:', error);
    await mongoose.disconnect();
    process.exit(1);
  } finally {
    // Close connection
    await mongoose.disconnect();
    console.log('MongoDB connection closed.');
    process.exit(0);
  }
}

// Run the script
createAdminUser();
