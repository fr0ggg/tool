-- FORMICA TAGLIAFOGLIE (stella N, shoot): le formiche sparano pezzetti di foglia affilati come sempre.
-- Ogni tanto una grida "TAGLIO SU MISURA!": sotto il nemico spunta una FOGLIA GIGANTE (cerchio = avviso)
-- e lungo il bordo corre la linea tratteggiata del ritaglio, "ZAC ZAC ZAC...". Finito il giro il disco
-- di foglia salta su di colpo come un trampolino e lo lancia in aria: "ZAC!". Poi il disco vola dalla
-- formica, che se lo porta sopra la testa come un ombrellino: "PER L'ORTO DI FUNGHI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF = Color3.fromRGB(90, 170, 60)
	local VEIN = Color3.fromRGB(190, 230, 140)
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
		local c = G.fxColor(item.fx, cL)
		S.hold(me, 1.8)
		local P = S.ground(G.pos(t))
		me.facing = G.flatDir(me.pos, P)
		local L = 3.4
		local R = 4.2
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.2, 0.2), color = cL, mat = "Grass", life = L })
		local vein = S.part({ size = Vector3.new(0.2, 0.36, 0.2), color = VEIN, life = L })
		local marks = {}
		for i = 1, N do
			marks[i] = S.part({ size = Vector3.new(0.3, 0.4, 0.9), color = VEIN, transp = 1, life = 2 })
		end
		-- pos = centro del disco, r = raggio, flip = rotazione, carry = sopra la formica
		local st = { pos = P + UP * 0.15, r = 0.1, flip = 0, carry = false }
		S.loop(function(dt, tt)
			if not disc.Parent then
				return false
			end
			if st.carry and me.alive then
				st.pos = me.pos + UP * (S.height(model) + 1.5)
			end
			local cf = CFrame.new(st.pos) * CFrame.Angles(st.flip, tt * (st.carry and 2 or 0), 0)
			disc.Size = Vector3.new(0.3, st.r * 2, st.r * 2)
			disc.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
			vein.Size = Vector3.new(0.2, 0.36, st.r * 1.9)
			vein.CFrame = cf
			return S.alive(rec) and me.alive
		end, L)
		S.say(model, "TAGLIO SU MISURA!", cL, 0.8)
		S.warn(P, R, 1.6, c)
		S.anim(0.3, function(a)
			st.r = R * S.ease.back(a)
		end)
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
			{ 1.6, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				for i = 1, N do
					S.remove(marks[i])
				end
				S.show("label", P + UP * 6, { tx = "ZAC!", c = cL, size = 1.4 })
				S.show("props", P + UP, { mode = "wedge", c = cL, c2 = VEIN, n = 8 })
				S.hit(me, P, R, 9 * k, { knock = 6, up = 30, fx = item.fx, bag = rec })
				S.anim(0.3, function(a)
					st.pos = P + UP * (0.15 + 5 * S.ease.out(a))
					st.flip = a * math.pi * 2
				end)
			end },
			{ 1.95, function()
				if not me.alive then
					return
				end
				local p0 = st.pos
				S.anim(0.6, function(a)
					st.pos = p0:Lerp(me.pos + UP * (S.height(model) + 1.5), a) + UP * math.sin(a * math.pi) * 3
					st.r = R - (R - 1.8) * a
				end, function()
					st.carry = true
					S.say(model, "PER L'ORTO DI FUNGHI!", cL, 0.8)
				end)
			end },
			{ 3.2, function()
				rec.leafBusy = nil
				S.fade(disc, 0.2)
				S.fade(vein, 0.2)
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
				pause = 1.8,
				next = G.now() + 0.5,
				fn = function(me, t)
					return snip(me, t, rec)
				end,
			}
		end,
	}
end
