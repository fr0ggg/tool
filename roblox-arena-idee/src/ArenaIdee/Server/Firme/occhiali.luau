-- OCCHIALI (stella L, beam): i raggi dalle lenti restano. Al primo colpo e poi ogni due, davanti al nemico
-- compare un paio di OCCHIALI giganti che fluttua e lo guarda... ma le lenti si appannano di colpo,
-- tutte bianche: "APPANNATI!". Le stanghette si piegano e le puliscono come tergicristalli, "SQUIK! SQUIK!",
-- "CLING!": brillano come nuove. Due raggi sottili prendono la mira (il cerchio e' l'avviso) e poi "ZAAAP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FRAME = Color3.fromRGB(30, 30, 35)
	local LENS = Color3.fromRGB(190, 225, 245)
	local FOG = Color3.fromRGB(245, 248, 250)
	local BEAM = Color3.fromRGB(120, 230, 255)
	local SIDE = CFrame.Angles(0, math.pi / 2, 0)

	local function play(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 60)
		if not e then
			return
		end
		local k = S.mul(item)
		local cF = item.colors[1] or FRAME
		local cL = item.colors[2] or LENS
		local c = G.fxColor(item.fx, BEAM)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local C = P - d * 6 + UP * 5
		local L = 3.3
		local rims, glass, temples, beams = {}, {}, {}, {}
		for i = 1, 2 do
			rims[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2.8, 2.8), color = cF, life = L })
			glass[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.34, 2.3, 2.3), color = cL, mat = "Glass", transp = 0.4, life = L })
			temples[i] = S.part({ size = Vector3.new(0.25, 0.3, 3.4), color = cF, life = L })
			beams[i] = S.part({ size = Vector3.new(0.2, 0.2, 1), color = c, neon = true, transp = 1, life = L })
		end
		local bridge = S.part({ size = Vector3.new(1, 0.3, 0.3), color = cF, life = L })
		-- fold = stanghette piegate davanti alle lenti; wipe = tergicristallo; fog = lenti appannate
		local st = { grow = 0, fold = 0, wipe = 0, beam = 0, thick = 0.2 }
		local face = CFrame.lookAt(C, C + d)
		local function lensPos(i)
			return face * CFrame.new((i == 1) and -1.9 or 1.9, 0, 0)
		end
		S.loop(function(dt, t)
			if not bridge.Parent then
				return false
			end
			local g = st.grow
			local f = face * CFrame.new(0, math.sin(t * 3) * 0.3, 0)
			for i = 1, 2 do
				local sx = (i == 1) and -1 or 1
				local lf = f * CFrame.new(sx * 1.9 * g, 0, 0)
				rims[i].CFrame = lf * SIDE
				glass[i].CFrame = lf * SIDE
				-- cerniera all'esterno della lente: aperta = stanghetta all'indietro, piegata = davanti alla lente
				local hinge = f * CFrame.new(sx * 3.3 * g, 0.3, 0)
				local ang = -sx * (st.fold * (math.pi / 2 + 0.25) + st.wipe)
				temples[i].CFrame = hinge * CFrame.Angles(0, ang, 0) * CFrame.new(0, 0, 1.7)
				if st.beam > 0 then
					local a = lf.Position
					local b = P + UP * 1
					local m = a:Lerp(b, 0.5)
					beams[i].Transparency = 0
					beams[i].Size = Vector3.new(st.thick, st.thick, (b - a).Magnitude)
					beams[i].CFrame = CFrame.lookAt(m, b)
				else
					beams[i].Transparency = 1
				end
			end
			bridge.CFrame = f * CFrame.new(0, 0.4, 0)
			return true
		end, L)
		S.anim(0.25, function(a)
			st.grow = S.ease.back(a)
		end)
		S.seq({
			{ 0.3, function()
				for i = 1, 2 do
					local gl = glass[i]
					S.anim(0.2, function(a)
						gl.Color = cL:Lerp(FOG, a)
						gl.Transparency = 0.4 - 0.35 * a
					end)
				end
				S.say(bridge, "APPANNATI!", FOG, 0.7)
			end },
			{ 0.65, function()
				S.anim(0.2, function(a)
					st.fold = a
				end)
			end },
			{ 0.85, function()
				S.say(bridge, "SQUIK! SQUIK!", cF, 0.6)
				S.anim(0.6, function(a)
					st.wipe = math.sin(a * math.pi * 4) * 0.5
					for i = 1, 2 do
						glass[i].Color = FOG:Lerp(cL, a)
						glass[i].Transparency = 0.05 + 0.35 * a
					end
				end)
			end },
			{ 1.45, function()
				st.wipe = 0
				S.anim(0.2, function(a)
					st.fold = 1 - a
				end)
				S.show("sparkle", lensPos(2).Position, { c = Color3.new(1, 1, 1), n = 6 })
				S.show("label", C + UP * 3, { tx = "CLING!", c = Color3.new(1, 1, 1), size = 0.8 })
				if e.alive then
					P = S.ground(G.pos(e))
				end
				S.warn(P, 3.5, 0.65, c)
				st.beam = 1
				st.thick = 0.15
			end },
			{ 2.1, function()
				st.thick = 1.1
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "ZAAAP!", c = c, size = 1.3 })
				S.fx("beamhit", { c = c, pos = P + UP })
				S.flash(P + UP, c, 5)
				S.hit(u, P, 3.5, 8 * k, { knock = 14, stun = 0.6, fx = item.fx, bag = w })
			end },
			{ 2.45, function()
				st.beam = 0
				for i = 1, 2 do
					S.fade(rims[i], 0.4)
					S.fade(glass[i], 0.4)
					S.fade(temples[i], 0.4)
				end
				S.fade(bridge, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 or G.now() - (w.fogT or -10) < 4 then
				return
			end
			w.fogT = G.now()
			play(ps, item, w)
		end,
	}
end
