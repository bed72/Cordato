import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:cordato/features/core/presentation/widgets/header_widget.dart';
import 'package:cordato/features/core/presentation/widgets/fields/text_field_widget.dart';
import 'package:cordato/features/core/presentation/widgets/buttons/elevated_button_widget.dart';

import 'package:cordato/features/user/domain/entities/user_entity.dart';

import 'package:cordato/features/user/presentation/screens/edit/bloc/edit_bloc.dart';
import 'package:cordato/features/user/presentation/screens/edit/bloc/edit_state.dart';
import 'package:cordato/features/user/presentation/screens/edit/mixins/edit_screen_state_mixin.dart';
import 'package:cordato/features/user/presentation/screens/edit/widgets/edit_user_app_bar_widget.dart';

final class const EditScreen({
  super.key,
  required final String initialName,
  required final EditBloc Function() bloc,
  required final ValueChanged<BuildContext> onBackPressed,
  required final void Function(BuildContext, UserEntity) onUpdated,
}) extends StatefulWidget {
  @override
  State<EditScreen> createState() => _EditScreenState();
}

final class _EditScreenState extends State<EditScreen>
    with EditScreenStateMixin {
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<EditBloc, EditState>(
      bloc: bloc,
      listener: (_, state) => handleUpdate(state),
      builder: (_, state) => _EditNameContentWidget(
        failure: nameFailure,
        onSubmitted: updateName,
        isEnabled: state.canSubmit,
        onNameChanged: onNameChanged,
        initialName: widget.initialName,
        isSubmitting: state.isSubmitting,
        onBackPressed: widget.onBackPressed,
        onTap: state.canSubmit && canUpdate ? updateName : null,
      ),
    );
  }
}

final class const _EditNameContentWidget({
  required final bool isEnabled,
  required final bool isSubmitting,
  required final String initialName,
  required final VoidCallback onSubmitted,
  required final ValueChanged<String> onNameChanged,
  required final ValueChanged<BuildContext> onBackPressed,
  required final String? failure,
  required final VoidCallback? onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: EditUserAppBarWidget(onBackPressed: onBackPressed),
      body: SafeArea(
        child: Padding(
          padding: const .fromLTRB(16.0, 0.0, 16.0, 16.0),
          child: Column(
            spacing: 16.0,
            crossAxisAlignment: .stretch,
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior: .onDrag,
                    padding: const .symmetric(vertical: 16.0),
                    child: Column(
                      spacing: 24.0,
                      crossAxisAlignment: .stretch,
                      children: [
                        const HeaderWidget(
                          title: 'Nome',
                          description: 'Atualize o seu nome de exibição.',
                        ),
                        TextFieldWidget(
                          hint: 'Nome',
                          label: 'Nome',
                          failure: failure,
                          enabled: isEnabled,
                          inputAction: .done,
                          keyboardType: .name,
                          onChanged: onNameChanged,
                          initialValue: initialName,
                          textCapitalization: .words,
                          onSubmitted: (_) => onSubmitted(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              ElevatedButtonWidget(
                onTap: onTap,
                label: 'Atualizar',
                isLoading: isSubmitting,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
