-- ELMO (stella G, potere): l'armatura normale resta. In piu' dal cielo cade un ELMO GIGANTE col
-- pennacchio sopra il nemico piu' vicino (prima il cerchio d'acciaio): "CLANG!" e lui resta chiuso
-- dentro. Un guanto di ferro bussa tre volte sulla cupola, "TOC! TOC! TOC!", e ogni colpo rimbomba
-- dentro come una campana. Alla fine la visiera si spalanca e l'elmo schizza in aria: "SVEGLIA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(175, 180, 190)
	local RED = Color3.fromRGB(210, 40, 40)

	local function drop(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or STEEL
		local c2 = item.colors[2] or RED
		local fxc = G.fxColor(item.fx, c1)
		local sz = math.clamp(item.size or 1, 0.8, 1.6)
		S.say(u.model, "CHIUDETE LA VISIERA!", c2, 0.9)
		G.after(0.25, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 50)
			if not e then
				return
			end
			local P = S.ground(G.pos(e))
			local R = 4 * sz
			local H = 7 * sz
			local face = G.flatDir(P, G.pos(u))
			S.warn(P, R, 0.7, fxc)
			local helm = S.model(item, { height = H })
			S.remove(helm, 4)
			local hcf = CFrame.lookAt(P + UP * 40, P + UP * 40 + face)
			S.place(helm, hcf)
			local plume = S.part({ size = Vector3.new(0.7, 2.6, 3.4) * sz, color = c2, mat = "Fabric", life = 4 })
			local visor = S.part({ size = Vector3.new(H * 0.55, H * 0.22, 0.35), color = c1, mat = "Metal", life = 4 })
			local fist = S.part({ size = Vector3.new(1.6, 1.6, 1.6) * sz, color = STEEL, mat = "Metal", transp = 1, life = 3.4 })
			local visorA, high, fistY = 0, 40, 0
			S.loop(function(dt, t)
				if not helm.Parent then
					return false
				end
				local cf = CFrame.lookAt(P + UP * high, P + UP * high + face)
				S.place(helm, cf)
				plume.CFrame = cf * CFrame.new(0, H * 1.05, 0.4) * CFrame.Angles(math.sin(t * 6) * 0.15, 0, 0)
				visor.CFrame = cf * CFrame.new(0, H * 0.62, -H * 0.42) * CFrame.Angles(visorA, 0, 0) * CFrame.new(0, H * 0.11, 0)
				if fist.Parent then
					fist.CFrame = cf * CFrame.new(H * 0.35, H * 1.15 + fistY, 0)
				end
				return t < 4
			end, 4.2)
			S.anim(0.7, function(a)
				high = 40 * (1 - a * a)
			end)
			S.seq({
				{ 0.7, function()
					if not (u.alive and helm.Parent) then
						return
					end
					S.show("label", P + UP * (H + 3), { tx = "CLANG!", c = c1, size = 1.2 })
					S.fx("thud", { pos = P, r = R })
					S.shake(P, 4)
					local _, list = S.hit(u, P, R, 7 * k, { knock = 0, fx = item.fx, bag = bag })
					for i = 1, #list do
						S.status(list[i].u, "glue", 2, 1, u)
					end
					S.warn(P, R, 1.4, c2)
					fist.Transparency = 0
				end },
			})
			for i = 1, 3 do
				local t0 = 1.0 + (i - 1) * 0.42
				S.seq({
					{ t0, function()
						S.anim(0.2, function(a)
							fistY = 2.2 * (1 - a) * (1 - a)
						end)
					end },
					{ t0 + 0.2, function()
						if not (u.alive and helm.Parent) then
							return
						end
						S.show("label", P + UP * (H + 2 + i), { tx = "TOC!", c = STEEL, size = 0.7 + i * 0.15 })
						S.show("ring", P + UP * (H * 0.5), { c = fxc, r = R + i, n = 1 })
						S.hit(u, P, R, 3 * k, { knock = 0, stun = 0.3, fx = item.fx, bag = bag })
					end },
				})
			end
			S.seq({
				{ 2.3, function()
					S.remove(fist)
					S.warn(P, R + 1, 0.6, c2)
					S.say(P + UP * (H + 2), "DRIIIN...", c2, 0.6)
					S.anim(0.4, function(a)
						visorA = -1.6 * S.ease.back(a)
					end)
				end },
				{ 2.9, function()
					S.anim(0.6, function(a)
						high = 30 * a * a
					end, function()
						S.fade(helm, 0.3)
						S.fade(plume, 0.3)
						S.fade(visor, 0.3)
					end)
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = "SVEGLIA!", c = c2, size = 1.3 })
					S.show("props", P + UP * 2, { mode = "cyl", c = STEEL, n = 8, size = 0.4 })
					S.hit(u, P, R + 1, 6 * k, { knock = 35, up = 40, fx = item.fx, bag = bag })
				end },
			})
		end, "elmo")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			drop(ps, item)
		end,
	}
end
