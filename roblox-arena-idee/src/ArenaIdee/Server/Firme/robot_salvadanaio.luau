-- ROBOT SALVADANAIO (stella N, summon): il porcellino-robot spara come sempre. Ogni tanto pero' si ferma:
-- "ORA DI RISPARMIARE!". La fessura sulla testa si apre e lui ingoia tutto quello che trova per terra:
-- tappi, bottoni e biglie volano dentro, "GNAM GNAM!". La pancia si gonfia, "TROPPO PIENO...", sotto il
-- nemico si accende il cerchio e... "HIC! HIC! HIC!": a ogni singhiozzo sputa una manciata di roba addosso
-- a lui. Alla fine, pancia vuota: "RISPARMI FINITI. RICOMINCIO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 150, 190)
	local STUFF = {
		{ "Cylinder", Vector3.new(0.25, 0.8, 0.8), Color3.fromRGB(230, 60, 60), "Metal" },
		{ "Ball", Vector3.new(0.6, 0.6, 0.6), Color3.fromRGB(80, 170, 255), "Glass" },
		{ "Cylinder", Vector3.new(0.2, 0.7, 0.7), Color3.fromRGB(255, 220, 90), "Plastic" },
	}

	local function gulp(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cP = item.colors[2] or PINK
		local c = G.fxColor(item.fx, cP)
		S.hold(me, 3.4)
		local h = S.height(model)
		local rad = math.clamp(me.radius or 1.5, 1, 3)
		local L = 3.5
		local snout = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1, 1), color = cP, life = L })
		local slot = S.part({ size = Vector3.new(1.4, 0.15, 0.4), color = Color3.fromRGB(40, 30, 30), life = L })
		local belly = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cP, transp = 0.3, life = L })
		local bits = {}
		for i = 1, 9 do
			local s = STUFF[(i - 1) % 3 + 1]
			bits[i] = S.part({ shape = s[1], size = s[2], color = s[3], mat = s[4], life = L })
		end
		local st = { open = 0, fat = 0 }
		S.loop(function(dt, tt)
			if not (snout.Parent and me.alive and model.Parent) then
				return false
			end
			local f = me.facing or Vector3.new(0, 0, -1)
			local base = S.face(me.pos, f)
			snout.CFrame = base * CFrame.new(0, h * 0.62, -rad - 0.1) * CFrame.Angles(0, math.pi / 2, 0)
			slot.CFrame = base * CFrame.new(0, h + 0.05 + st.open * 0.3, 0) * CFrame.Angles(st.open * 1.2, 0, 0)
			local b = 0.1 + st.fat * (rad * 2.4) + math.sin(tt * 20) * 0.1 * st.fat
			belly.Size = Vector3.new(b, b, b)
			belly.CFrame = base * CFrame.new(0, h * 0.4, -rad * 0.4)
			return true
		end, L)
		S.say(model, "ORA DI RISPARMIARE!", cP, 0.6)
		-- ingoia la roba sparsa per terra
		local mouth = me.pos + UP * (h + 0.3)
		for i = 1, 9 do
			local a = i * 2 * math.pi / 9
			local from = S.ground(me.pos + Vector3.new(math.cos(a), 0, math.sin(a)) * (4 + (i % 3) * 1.5)) + UP * 0.3
			bits[i].CFrame = CFrame.new(from)
			G.after(0.15 + i * 0.07, function()
				if bits[i].Parent then
					S.fly(bits[i], from, mouth, 0.3, 2, function()
						bits[i].Transparency = 1
					end, 1)
				end
			end, "salvadanaio gnam")
		end
		S.anim(0.2, function(a)
			st.open = a
		end)
		G.after(0.6, function()
			S.say(model, "GNAM GNAM GNAM!", cP, 0.5)
		end, "salvadanaio gnam2")
		local P
		G.after(1.0, function()
			if not (me.alive and S.alive(rec) and t.alive) then
				return
			end
			P = S.ground(G.pos(t))
			local d = G.flatDir(me.pos, P)
			if d.Magnitude > 0.01 then
				me.facing = d
			end
			S.anim(0.5, function(a)
				st.fat = S.ease.back(a)
			end)
			S.say(model, "TROPPO PIENO...", cP, 0.6)
			S.warn(P, 4, 1.15, c)
		end, "salvadanaio pieno")
		for n = 1, 3 do
			G.after(1.6 + (n - 1) * 0.42, function()
				if not (P and me.alive and S.alive(rec) and model.Parent) then
					return
				end
				st.fat = 1 - n / 3
				-- ogni singhiozzo mira di nuovo (cerchio 0,55 s prima che la roba atterri)
				local Q = P
				if n > 1 and t.alive then
					Q = S.ground(G.pos(t))
					S.warn(Q, 4, 0.55, c)
				end
				S.show("label", me.pos + UP * (h + 2), { tx = "HIC!", c = cP, size = 0.9 })
				local from = me.pos + UP * (h * 0.6)
				for j = 1, 3 do
					local b = bits[(n - 1) * 3 + j]
					if b.Parent then
						b.Transparency = 0
						local a = j * 2.1 + n
						S.fly(b, from, S.ground(Q + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.6) + UP * 0.3, 0.55, 4, function()
							S.fade(b, 0.4)
						end, 2)
					end
				end
				G.after(0.55, function()
					if S.alive(rec) and me.alive then
						S.show("props", Q + UP, { mode = (n == 2) and "ball" or "cyl", c = STUFF[n][3], c2 = cP, n = 6, size = 0.4 })
						S.hit(me, Q, 4, 4 * k, { knock = 3, slow = 1, fx = item.fx, bag = rec })
					end
				end, "salvadanaio sputo")
			end, "salvadanaio hic")
		end
		G.after(2.9, function()
			st.open = 0
			if model.Parent then
				S.say(model, "RISPARMI FINITI. RICOMINCIO!", cP, 0.6)
			end
		end, "salvadanaio fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 28,
				pause = 3.4,
				fn = function(me, t)
					return gulp(me, t, rec)
				end,
			}
		end,
	}
end
