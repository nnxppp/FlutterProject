import 'package:flutter/material.dart';
import 'package:kartset_app/model/labSample.dart';

class LabInfoDisplay extends StatelessWidget {
  final LabSample lab;

  const LabInfoDisplay({super.key, required this.lab});

  @override
  Widget build(BuildContext context) {
    final Map<String, String> labMap = {
      "crop_rotation": lab.crop_rotation,
      "cur_land_use": lab.cur_land_use,
      "cur_vegetation": lab.cur_vegetation,
      "cur_vegetation_meth": lab.cur_vegetation_meth,
      "drainage_class": lab.drainage_class,
      "extreme_event": lab.extreme_event,
      "fao_class": lab.fao_class,
      "fire": lab.fire,
      "flooding": lab.flooding,
      "heavy_metals": lab.heavy_metals,
      "heavy_metals_meth": lab.heavy_metals_meth,
      "horizon_meth": lab.horizon_meth,
      "link_addit_analys": lab.link_addit_analys,
      "link_class_info": lab.link_class_info,
      "link_climate_info": lab.link_climate_info,
      "local_class": lab.local_class,
      "local_class_meth": lab.local_class_meth,
      "microbial_biomass": lab.microbial_biomass,
      "microbial_biomass_meth": lab.microbial_biomass_meth,
      "misc_param": lab.misc_param,
      "neg_cont_type": lab.neg_cont_type,
      "omics_observ_id": lab.omics_observ_id,
      "ph": lab.ph,
      "ph_meth": lab.ph_meth,
      "pool_dna_extracts": lab.pool_dna_extracts,
      "pos_cont_type": lab.pos_cont_type,
      "previous_land_use": lab.previous_land_use,
      "previous_land_use_meth": lab.previous_land_use_meth,
      "profile_position": lab.profile_position,
      "rel_to_oxygen": lab.rel_to_oxygen,
      "salinity_meth": lab.salinity_meth,
      "samp_size": lab.samp_size,
      "samp_vol_we_dna_ext": lab.samp_vol_we_dna_ext,
      "season_precpt": lab.season_precpt,
      "season_temp": lab.season_temp,
      "sieving": lab.sieving,
      "size_frac": lab.size_frac,
      "slope_aspect": lab.slope_aspect,
      "slope_gradient": lab.slope_gradient,
      "soil_horizon": lab.soil_horizon,
      "soil_text_measure": lab.soil_text_measure,
      "soil_texture_meth": lab.soil_texture_meth,
      "soil_type": lab.soil_type,
      "soil_type_meth": lab.soil_type_meth,
      "source_material_id": lab.source_material_id,
      "store_cond": lab.store_cond,
      "tillage": lab.tillage,
      "tot_n_meth": lab.tot_n_meth,
      "tot_nitro": lab.tot_nitro,
      "tot_nitro_cont_meth": lab.tot_nitro_cont_meth,
      "tot_org_c_meth": lab.tot_org_c_meth,
      "tot_org_carb": lab.tot_org_carb,
      "water_content": lab.water_content,
      "water_content_soil_meth": lab.water_content_soil_meth,
    };

    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      margin: const EdgeInsets.only(top: 20),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Lab Information Saved",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.brown,
              ),
            ),
            const SizedBox(height: 20),

            ...labMap.entries.map((e) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.key,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 4),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F7F7),
                        border: Border.all(color: Colors.black12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(e.value.isEmpty ? "-" : e.value),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}
