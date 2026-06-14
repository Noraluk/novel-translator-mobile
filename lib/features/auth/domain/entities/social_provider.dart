enum SocialProvider {
  google('google'),
  facebook('facebook'),
  line('line');

  const SocialProvider(this.wireName);

  final String wireName;
}
