import 'package:flutter/material.dart';
import 'package:kartset_app/model/labSample.dart';

class LabFormWidget extends StatefulWidget {
  final Function(LabSample lab) onSave;

  const LabFormWidget({super.key, required this.onSave});

  @override
  State<LabFormWidget> createState() => _LabFormWidgetState();
}

class _LabFormWidgetState extends State<LabFormWidget> {
  final Map<String, TextEditingController> ctrl = {
    "crop_rotation": TextEditingController(),
    "cur_land_use": TextEditingController(),
    "cur_vegetation": TextEditingController(),
    "cur_vegetation_meth": TextEditingController(),
    "drainage_class": TextEditingController(),
    "extreme_event": TextEditingController(),
    "fao_class": TextEditingController(),
    "fire": TextEditingController(),
    "flooding": TextEditingController(),
    "heavy_metals": TextEditingController(),
    "heavy_metals_meth": TextEditingController(),
    "horizon_meth": TextEditingController(),
    "link_addit_analys": TextEditingController(),
    "link_class_info": TextEditingController(),
    "link_climate_info": TextEditingController(),
    "local_class": TextEditingController(),
    "local_class_meth": TextEditingController(),
    "microbial_biomass": TextEditingController(),
    "microbial_biomass_meth": TextEditingController(),
    "misc_param": TextEditingController(),
    "neg_cont_type": TextEditingController(),
    "omics_observ_id": TextEditingController(),
    "ph": TextEditingController(),
    "ph_meth": TextEditingController(),
    "pool_dna_extracts": TextEditingController(),
    "pos_cont_type": TextEditingController(),
    "previous_land_use": TextEditingController(),
    "previous_land_use_meth": TextEditingController(),
    "profile_position": TextEditingController(),
    "rel_to_oxygen": TextEditingController(),
    "salinity_meth": TextEditingController(),
    "samp_size": TextEditingController(),
    "samp_vol_we_dna_ext": TextEditingController(),
    "season_precpt": TextEditingController(),
    "season_temp": TextEditingController(),
    "sieving": TextEditingController(),
    "size_frac": TextEditingController(),
    "slope_aspect": TextEditingController(),
    "slope_gradient": TextEditingController(),
    "soil_horizon": TextEditingController(),
    "soil_text_measure": TextEditingController(),
    "soil_texture_meth": TextEditingController(),
    "soil_type": TextEditingController(),
    "soil_type_meth": TextEditingController(),
    "source_material_id": TextEditingController(),
    "store_cond": TextEditingController(),
    "tillage": TextEditingController(),
    "tot_n_meth": TextEditingController(),
    "tot_nitro": TextEditingController(),
    "tot_nitro_cont_meth": TextEditingController(),
    "tot_org_c_meth": TextEditingController(),
    "tot_org_carb": TextEditingController(),
    "water_content": TextEditingController(),
    "water_content_soil_meth": TextEditingController(),
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Lab Information",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),

        //---- BUILD ALL TEXTFIELDS ----
        ...ctrl.entries.map((e) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: TextField(
              controller: e.value,
              decoration: InputDecoration(
                labelText: e.key,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
          );
        }).toList(),

        const SizedBox(height: 20),

        Center(
          child: ElevatedButton(
            onPressed: () {
              LabSample lab = LabSample(
                crop_rotation: ctrl["crop_rotation"]!.text,
                cur_land_use: ctrl["cur_land_use"]!.text,
                cur_vegetation: ctrl["cur_vegetation"]!.text,
                cur_vegetation_meth: ctrl["cur_vegetation_meth"]!.text,
                drainage_class: ctrl["drainage_class"]!.text,
                extreme_event: ctrl["extreme_event"]!.text,
                fao_class: ctrl["fao_class"]!.text,
                fire: ctrl["fire"]!.text,
                flooding: ctrl["flooding"]!.text,
                heavy_metals: ctrl["heavy_metals"]!.text,
                heavy_metals_meth: ctrl["heavy_metals_meth"]!.text,
                horizon_meth: ctrl["horizon_meth"]!.text,
                link_addit_analys: ctrl["link_addit_analys"]!.text,
                link_class_info: ctrl["link_class_info"]!.text,
                link_climate_info: ctrl["link_climate_info"]!.text,
                local_class: ctrl["local_class"]!.text,
                local_class_meth: ctrl["local_class_meth"]!.text,
                microbial_biomass: ctrl["microbial_biomass"]!.text,
                microbial_biomass_meth: ctrl["microbial_biomass_meth"]!.text,
                misc_param: ctrl["misc_param"]!.text,
                neg_cont_type: ctrl["neg_cont_type"]!.text,
                omics_observ_id: ctrl["omics_observ_id"]!.text,
                ph: ctrl["ph"]!.text,
                ph_meth: ctrl["ph_meth"]!.text,
                pool_dna_extracts: ctrl["pool_dna_extracts"]!.text,
                pos_cont_type: ctrl["pos_cont_type"]!.text,
                previous_land_use: ctrl["previous_land_use"]!.text,
                previous_land_use_meth: ctrl["previous_land_use_meth"]!.text,
                profile_position: ctrl["profile_position"]!.text,
                rel_to_oxygen: ctrl["rel_to_oxygen"]!.text,
                salinity_meth: ctrl["salinity_meth"]!.text,
                samp_size: ctrl["samp_size"]!.text,
                samp_vol_we_dna_ext: ctrl["samp_vol_we_dna_ext"]!.text,
                season_precpt: ctrl["season_precpt"]!.text,
                season_temp: ctrl["season_temp"]!.text,
                sieving: ctrl["sieving"]!.text,
                size_frac: ctrl["size_frac"]!.text,
                slope_aspect: ctrl["slope_aspect"]!.text,
                slope_gradient: ctrl["slope_gradient"]!.text,
                soil_horizon: ctrl["soil_horizon"]!.text,
                soil_text_measure: ctrl["soil_text_measure"]!.text,
                soil_texture_meth: ctrl["soil_texture_meth"]!.text,
                soil_type: ctrl["soil_type"]!.text,
                soil_type_meth: ctrl["soil_type_meth"]!.text,
                source_material_id: ctrl["source_material_id"]!.text,
                store_cond: ctrl["store_cond"]!.text,
                tillage: ctrl["tillage"]!.text,
                tot_n_meth: ctrl["tot_n_meth"]!.text,
                tot_nitro: ctrl["tot_nitro"]!.text,
                tot_nitro_cont_meth: ctrl["tot_nitro_cont_meth"]!.text,
                tot_org_c_meth: ctrl["tot_org_c_meth"]!.text,
                tot_org_carb: ctrl["tot_org_carb"]!.text,
                water_content: ctrl["water_content"]!.text,
                water_content_soil_meth:
                    ctrl["water_content_soil_meth"]!.text,
              );

              widget.onSave(lab);

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Lab data saved")),
              );
            },
            child: const Text("SAVE LAB"),
          ),
        )
      ],
    );
  }
}
