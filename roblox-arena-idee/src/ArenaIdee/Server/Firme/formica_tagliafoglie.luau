-- FORMICA TAGLIAFOGLIE (stella N, shoot): le formiche sparano pezzetti di foglia affilati come sempre.
-- Ogni tanto una grida "TAGLIO SU MISURA!": sotto il nemico spunta una FOGLIA GIGANTE (cerchio = avviso)
-- e lungo il bordo corre la linea tratteggiata del ritaglio, "ZAC ZAC ZAC...". Finito il giro sbucano
-- quattro formichine che sollevano il disco col nemico sopra: "TRASPORTO ECCEZIONALE!", lo portano in
-- parata di lato e poi lo inclinano di colpo, rovesciandolo per terra: "SCARICO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF = Color3.fromRGB(90, 170, 60)
	local VEIN = Color3.fromRGB(190, 230, 140)
	local ANT = Color3.fromRGB(150, 60, 30)
	local N = 10

	local function snip(me, t, rec)
		local model = me.model
		if rec.leafBusy or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.leafBusy = true
		local item = rec.item
		local k = S.mul(item)
		local cL = item.colors[2] or LEAF
		local cA = item.colors[1] or ANT
		local c = G.fxColor(item.fx, cL)
		S.hold(me, 1.6)
		local P = S.ground(G.pos(t))
		local fd = G.flatDir(me.pos, P)
		if fd.Magnitude < 0.1 then
			fd = Vector3.new(0, 0, -1)
		end
		me.facing = fd
		local away = Vector3.new(-fd.Z, 0, fd.X)
		local L = 3.6
		local R = 4.2
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.2, 0.2), color = cL, mat = "Grass", life = L })
		local vein = S.part({ size = Vector3.new(0.2, 0.36, 0.2), color = VEIN, life = L })
		local plate = S.part({ size = Vector3.new(2 * R, 0.3, 2 * R), color = cL, transp = 1, life = L })
		local marks, ants = {}, {}
		for i = 1, N do
			marks[i] = S.part({ size = Vector3.new(0.3, 0.4, 0.9), color = VEIN, transp = 1, life = 2 })
		end
		-- pos = centro del disco, r = raggio, tilt = inclinazione, lift = formiche sotto (0..1)
		local st = { pos = P + UP * 0.15, r = 0.1, tilt = 0, lift = 0 }
		S.loop(function(dt, tt)
			if not disc.Parent then
				return false
			end
			local cf = CFrame.new(st.pos) * CFrame.fromAxisAngle(fd, st.tilt)
			disc.Size = Vector3.new(0.3, st.r * 2, st.r * 2)
			disc.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
			vein.Size = Vector3.new(0.2, 0.36, st.r * 1.9)
			vein.CFrame = cf
			plate.CFrame = CFrame.new(st.pos)
			for i = 1, #ants do
				local a = i * math.pi / 2 + 0.6
				local leg = math.abs(math.sin(tt * 14 + i)) * 0.3
				local q = st.pos + Vector3.new(math.cos(a), 0, math.sin(a)) * (st.r * 0.6)
				ants[i].CFrame = CFrame.new(q - UP * (0.9 * st.lift - leg))
			end
			return S.alive(rec) and me.alive
		end, L)
		S.say(model, "TAGLIO SU MISURA!", cL, 0.8)
		S.warn(P, R, 1.6, c)
		S.anim(0.3, function(a)
			st.r = R * S.ease.back(a)
		end)
		local riders = {}
		S.seq({
			{ 0.35, function()
				S.show("glyphs", P + UP * 3, { tx = "ZAC", c = VEIN, n = 4, mode = "orbit", r = R })
				S.anim(1.1, function(a)
					local m = math.ceil(a * N)
					for i = 1, m do
						local ang = i / N * math.pi * 2
						marks[i].Transparency = 0
						marks[i].CFrame = CFrame.new(P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R + UP * 0.4) * CFrame.Angles(0, -ang, 0)
					end
				end)
			end },
			{ 0.9, function()
				if me.alive and S.alive(rec) then
					S.hit(me, P, R, 3 * k, { knock = 0, slow = 1, fx = item.fx, bag = rec })
				end
			end },
			-- le formichine sollevano il disco col nemico sopra
			{ 1.6, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				for i = 1, N do
					S.remove(marks[i])
				end
				for i = 1, 4 do
					ants[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.7, 1.2), color = cA, life = L - 1.6 })
				end
				S.show("label", P + UP * 7, { tx = "TRASPORTO ECCEZIONALE!", c = cL, size = 1.1 })
				local _, list = S.hit(me, P, R, 5 * k, { knock = 0, stun = 1.3, fx = item.fx, bag = rec })
				riders = list or {}
				S.anim(0.25, function(a)
					st.lift = a
					st.pos = P + UP * (0.15 + 1.5 * a)
				end, function()
					for i = 1, #riders do
						S.ride(riders[i].u, plate, 1)
					end
				end)
			end },
			{ 1.9, function()
				local p0 = st.pos
				S.anim(0.9, function(a)
					st.pos = p0 + away * (6 * a) + UP * (math.abs(math.sin(a * math.pi * 3)) * 0.4)
				end)
				S.warn(S.ground(p0 + away * 6), R, 0.85, c)
				S.say(model, "UN, DUE! UN, DUE!", cA, 0.6)
			end },
			{ 2.8, function()
				for i = 1, #riders do
					S.unride(riders[i].u)
				end
				if not (me.alive and S.alive(rec)) then
					return
				end
				local Q = S.ground(st.pos)
				S.anim(0.2, function(a)
					st.tilt = a * 1.2
				end)
				S.show("label", Q + UP * 6, { tx = "SCARICO!", c = cL, size = 1.3 })
				S.show("props", Q + UP, { mode = "wedge", c = cL, c2 = VEIN, n = 8 })
				S.hit(me, Q, R, 8 * k, { knock = 28, up = 12, fx = item.fx, bag = rec })
				S.say(model, "PER L'ORTO DI FUNGHI!", cL, 0.7)
			end },
			{ 3.2, function()
				rec.leafBusy = nil
				S.fade(disc, 0.3)
				S.fade(vein, 0.3)
				for i = 1, #ants do
					S.fade(ants[i], 0.3)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 6,
				range = 32,
				pause = 1.6,
				next = G.now() + 0.5,
				fn = function(me, t)
					return snip(me, t, rec)
				end,
			}
		end,
	}
end
