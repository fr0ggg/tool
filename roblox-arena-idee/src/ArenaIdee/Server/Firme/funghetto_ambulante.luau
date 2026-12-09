-- FUNGHETTO AMBULANTE (stella J, summon): i funghetti corrono e scoppiano in spore come sempre. Ma ogni
-- tanto uno si ferma: "CHE SETE!". Sopra di lui arriva una nuvoletta che gli piove in testa e il funghetto
-- beve e CRESCE a scatti, "GLU... GLU... CRESCO!", finche' e' un fungone gigante piegato sul nemico, col
-- cappello che gli fa ombra (l'avviso). "SCROLLATA!": il cappello trema e gli scarica addosso una pioggia
-- di spore, poi il fungone si sgonfia e torna piccolo con un "PUF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEM = Color3.fromRGB(245, 235, 215)
	local CAP = Color3.fromRGB(240, 120, 40)
	local CLOUD = Color3.fromRGB(225, 230, 240)
	local DROP = Color3.fromRGB(110, 170, 255)

	local function grow(me, t, rec)
		if me.cresce or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local capC = item.colors[1] or CAP
		local stemC = item.colors[2] or STEM
		local c = G.fxColor(item.fx, capC)
		me.cresce = true
		S.hold(me, 2.6)
		local B = S.ground(me.pos)
		local d = G.flatDir(B, G.pos(t))
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local lean = math.clamp((S.ground(G.pos(t)) - B).Magnitude, 3, 9)
		local P = B + d * lean
		local L = 2.8
		local stem = S.part({ size = Vector3.new(1, 1, 1), color = stemC, life = L })
		local cap = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = capC, life = L })
		local dots = {}
		for i = 1, 3 do
			dots[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.5, 0.9), color = stemC, life = L })
		end
		local cloud, drops = {}, {}
		for i = 1, 3 do
			cloud[i] = S.part({ shape = "Ball", size = Vector3.new(2.6, 1.8, 2.6), color = CLOUD, life = 1.4 })
			drops[i] = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.6, 0.3), color = DROP, neon = true, life = 1.4 })
		end
		-- g = quanto e' cresciuto (0..1), wob = tremolio del cappello
		local st = { g = 0, wob = 0 }
		S.loop(function(dt, tt)
			if not stem.Parent then
				return false
			end
			local h = 1.5 + 8 * st.g
			local top = B + UP * h + d * lean * st.g + Vector3.new(math.sin(tt * 40), 0, math.cos(tt * 37)) * 0.25 * st.wob
			local mid = (B + top) / 2
			local w = 0.9 + 1.4 * st.g
			stem.Size = Vector3.new(w, (top - B).Magnitude, w)
			stem.CFrame = CFrame.lookAt(mid, top) * CFrame.Angles(-math.pi / 2, 0, 0)
			local cw = 2.4 + 8.5 * st.g
			cap.Size = Vector3.new(cw, cw * 0.45, cw)
			cap.CFrame = CFrame.new(top + UP * cw * 0.12)
			for i = 1, 3 do
				local a = i * 2.1
				dots[i].CFrame = CFrame.new(top + UP * cw * 0.3 + Vector3.new(math.cos(a), 0, math.sin(a)) * cw * 0.25)
			end
			for i = 1, 3 do
				if cloud[i].Parent then
					cloud[i].CFrame = CFrame.new(B + UP * 9 + Vector3.new((i - 2) * 1.8, math.sin(tt * 3 + i) * 0.2, 0))
					local y = 8 - ((tt * 14 + i * 2.7) % 7)
					drops[i].CFrame = CFrame.new(B + UP * y + Vector3.new((i - 2) * 1.2, 0, 0.4))
				end
			end
			return true
		end, L)
		S.say(me.model, "CHE SETE!", c, 0.6)
		-- cresce a scatti: tre sorsi
		local words = { "GLU...", "GLU...", "CRESCO!" }
		for i = 1, 3 do
			G.after(0.2 + (i - 1) * 0.3, function()
				if not stem.Parent then
					return
				end
				local g0 = st.g
				S.anim(0.18, function(a)
					st.g = g0 + (i / 3 - g0) * S.ease.back(a)
				end)
				S.show("label", B + UP * (3 + i * 2.5), { tx = words[i], c = DROP, size = 0.6 + i * 0.15 })
			end, "funghetto")
		end
		G.after(1.0, function()
			for i = 1, 3 do
				S.fade(cloud[i], 0.3)
				S.fade(drops[i], 0.2)
			end
			S.warn(P, 5, 0.85, c)
			st.wob = 1
		end, "funghetto")
		G.after(1.85, function()
			st.wob = 0
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.show("label", P + UP * 11, { tx = "SCROLLATA!", c = c, size = 1.2 })
			S.show("smoke", P + UP * 4, { c = c, n = 10, r = 4 })
			S.fx("cloud", { c = c, pos = P + UP * 1.5, r = 5, time = 1 })
			S.hit(me, P, 5, 9 * k, { knock = 6, slow = 1.2, fx = item.fx, bag = rec })
		end, "funghetto")
		G.after(2.25, function()
			S.anim(0.25, function(a)
				st.g = 1 - a
			end, function()
				S.fx("poof", { c = capC, pos = B + UP, r = 2 })
				S.show("label", B + UP * 4, { tx = "PUF!", c = capC, size = 0.8 })
				S.remove(stem)
				S.remove(cap)
				for i = 1, 3 do
					S.remove(dots[i])
				end
				me.cresce = nil
			end)
		end, "funghetto")
		G.after(2.8, function()
			me.cresce = nil
		end, "funghetto")
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.fungoN = (rec.fungoN or 0) + 1
			u.special = {
				every = 6,
				range = 10,
				pause = 2.6,
				next = G.now() + 0.3 + (rec.fungoN - 1) * 2.5,
				fn = function(me, target)
					return grow(me, target, rec)
				end,
			}
		end,
	}
end
