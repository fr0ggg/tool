-- ORSO POLARE (stella D, creatura): l'orso morde e congela come sempre. Ogni tanto si ferma, alza le
-- zampe davanti ("BRRR...") e le sbatte a terra: dal punto d'impatto una crepa azzurra corre fino al
-- nemico e sotto di lui affiora una lastra di ghiaccio (cerchio: l'avviso). La lastra si impenna come
-- un'altalena e lo catapulta in aria ghiacciato ("BRRR!"), poi ricade e si spacca in schegge.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(170, 230, 255)
	local CRACK = Color3.fromRGB(60, 150, 255)

	local function floe(me, t, rec)
		if not (me.model and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, ICE)
		local spot = S.ground(G.pos(t))
		local dir = G.flatDir(me.pos, spot)
		local r = 4.5 * math.clamp(item.size or 1, 0.8, 1.5)
		S.hold(me, 2)
		me.facing = dir
		-- zampe alzate...
		S.pose(me.model, "LegFL", CFrame.Angles(-1.1, 0, 0), 0.3)
		S.pose(me.model, "LegFR", CFrame.Angles(-1.1, 0, 0), 0.3)
		S.say(me.model, "BRRR...", c, 0.8)
		S.warn(spot, r, 1.1, c)
		local slab = S.part({ size = Vector3.new(r * 1.8, 0.6, r * 1.3), cf = S.face(spot - UP * 0.4, dir), color = c, mat = "Ice", transp = 0.25, life = 2.4 })
		S.seq({
			-- ...e sbattute a terra: la crepa corre verso il nemico
			{ 0.35, function()
				S.pose(me.model, "LegFL", CFrame.new(), 0.1)
				S.pose(me.model, "LegFR", CFrame.new(), 0.1)
				if not me.alive then
					return
				end
				local from = S.ground(me.pos + dir * 2)
				S.shake(from, 1)
				S.fx("crater", { pos = from, r = 2.5 })
				local len = (spot - from).Magnitude
				for i = 1, 3 do
					local a0 = from:Lerp(spot, (i - 1) / 3)
					local a1 = from:Lerp(spot, i / 3)
					local wob = Vector3.new(-dir.Z, 0, dir.X) * ((i % 2 == 0) and 0.6 or -0.6)
					local seg = S.part({ size = Vector3.new(0.3, 0.1, len / 3 + 0.4), cf = CFrame.lookAt((a0 + a1) / 2 + wob + UP * 0.06, a1 + UP * 0.06), color = CRACK, neon = true, life = 1.4 })
					S.fade(seg, 1.3)
				end
				-- la lastra affiora
				S.anim(0.3, function(a)
					if slab.Parent then
						slab.CFrame = S.face(spot - UP * (0.4 - a * 0.6), dir)
					end
				end)
			end },
			-- l'altalena: la lastra si impenna e catapulta
			{ 1.1, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.anim(0.18, function(a)
					if slab.Parent then
						slab.CFrame = S.face(spot + UP * 0.2, dir) * CFrame.new(0, 0, r * 0.65) * CFrame.Angles(0.9 * a, 0, 0) * CFrame.new(0, 0, -r * 0.65)
					end
				end)
				S.show("label", spot + UP * 5, { tx = "BRRR!", c = c })
				S.fx("spikes", { pos = spot, r = r, c = c })
				S.hit(me, spot, r, 9 * k, { knock = 20, up = 80, freeze = 1, fx = item.fx, bag = rec })
			end },
			-- ricade e si spacca
			{ 1.7, function()
				if slab.Parent then
					local at = slab.Position
					S.remove(slab)
					S.show("props", at, { c = c, n = 10, mode = "wedge", size = 0.6 })
					S.say(at + UP * 2, "CRACK!", CRACK, 0.6)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 22,
				pause = 2,
				fn = function(me, t)
					return floe(me, t, rec)
				end,
			}
		end,
	}
end
