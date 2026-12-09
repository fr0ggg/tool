-- RAPPER (stella G, arma): le rime a raffica restano. Al primo colpo e poi ogni 15 fai la RIMA BACIATA: "YO,
-- ASCOLTA!", sotto il nemico si accende il cerchio dorato e due mattoni di parole volano ai suoi lati, prima
-- uno ("CUORE...") e poi l'altro che fa rima ("...AMORE!"). Quando la rima e' completa i due mattoni si
-- chiudono di colpo su di lui come due piatti della batteria, "RIMA BACIATA!", e lo lasciano stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 60)
	local INK = Color3.fromRGB(25, 25, 30)
	local RHYMES = {
		{ "CUORE...", "...AMORE!" },
		{ "GATTO...", "...MATTO!" },
		{ "SOLE...", "...PAROLE!" },
		{ "PIZZA...", "...STIZZA!" },
		{ "RIMA...", "...PRIMA!" },
	}

	local function kiss(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local e = S.enemy(u, 40)
		if not e then
			return false
		end
		w.rk = ((w.rk or 0) % #RHYMES) + 1
		local pair = RHYMES[w.rk]
		local k = S.mul(item)
		local cA = G.fxColor(item.fx, item.colors[1] or GOLD)
		local cB = item.colors[2] or INK
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local L = 2
		local blocks = {
			S.part({ size = Vector3.new(0.9, 2.6, 3.4), color = cA, neon = true, life = L }),
			S.part({ size = Vector3.new(0.9, 2.6, 3.4), color = cB, life = L }),
		}
		local hand = G.pos(u) + UP * 2.5
		S.say(u.model, "YO, ASCOLTA!", cA, 0.7)
		S.warn(P, 3.5, 1.1, cA)
		local spots = { P - sd * 5 + UP * 2, P + sd * 5 + UP * 2 }
		for i = 1, 2 do
			local b = blocks[i]
			b.CFrame = CFrame.lookAt(hand, hand + sd)
			G.after(0.1 + (i - 1) * 0.4, function()
				if not (u.alive and b.Parent) then
					return
				end
				S.fly(b, hand, spots[i], 0.3, 3)
				G.after(0.3, function()
					if b.Parent then
						b.CFrame = CFrame.lookAt(spots[i], spots[i] + sd)
						S.show("label", spots[i] + UP * 3, { tx = pair[i], c = (i == 1) and cA or Color3.new(1, 1, 1), size = 0.9 })
					end
				end, "rapper parola")
			end, "rapper mattone")
		end
		G.after(0.9, function()
			S.anim(0.2, function(a)
				local q = a * a
				for i = 1, 2 do
					local b = blocks[i]
					if b.Parent then
						local p = spots[i]:Lerp(P + UP * 2 + sd * ((i == 1) and -0.5 or 0.5), q)
						b.CFrame = CFrame.lookAt(p, p + sd)
					end
				end
			end)
		end, "rapper chiusura")
		G.after(1.12, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 6, { tx = "RIMA BACIATA!", c = cA, size = 1.2 })
			S.show("ring", P + UP * 2, { c = cA, r = 5 })
			S.shake(P, 0.4)
			S.hit(u, P, 3.5, 7 * k, { knock = 6, stun = 0.7, fx = item.fx, bag = w })
			for i = 1, 2 do
				local b = blocks[i]
				if b.Parent then
					local out = (i == 1) and -sd or sd
					S.fly(b, b.Position, S.ground(P + out * 4) + UP * 0.5, 0.35, 3)
					S.fade(b, 0.5)
				end
			end
		end, "rapper rima")
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 15 ~= 1 then
				return false
			end
			return kiss(ps, item, w)
		end,
	}
end
