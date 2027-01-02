-- RIGHELLO (stella E, arma): le bacchettate normali restano, ma a ogni colpo il righello si ALLUNGA
-- davanti a te e si accende la tacca: "10 cm", "20 cm"... Al terzo colpo e' lunghissimo ("30 cm!"):
-- si alza sopra la testa, una riga d'avviso si disegna a terra lungo tutta la sua lunghezza, poi cala
-- di piatto: "TAC!". Chi viene preso resta con le mani rosse e soffia sulle dita ("FFFU! FFFU!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(140, 200, 240)
	local MARK = Color3.fromRGB(30, 50, 120)
	local OUCH = Color3.fromRGB(240, 70, 60)

	-- il righello "fantasma" che si allunga: asta + tacche, lungo L, davanti a te
	local function ruler(u, d, L, c, life)
		local p0 = G.pos(u) + UP * 1.2
		local cf = CFrame.lookAt(p0, p0 + d) * CFrame.new(0, 0, -L / 2 - 1)
		local bar = S.part({ size = Vector3.new(1, 0.15, L), cf = cf, color = c, transp = 0.25, life = life })
		local n = math.floor(L / 3)
		for i = 1, n do
			S.part({ size = Vector3.new(0.5, 0.17, 0.12), cf = cf * CFrame.new(-0.25, 0, L / 2 - i * 3), color = MARK, life = life })
		end
		return bar, cf
	end

	local function smack(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = item.colors[1] or BLUE
		local fxc = G.fxColor(item.fx, OUCH)
		local L = 16 * math.clamp(item.size or 1, 0.8, 1.5)
		local d = S.dir(u, ps.aim)
		local a0 = G.pos(u) + d * 1.5
		local a1 = G.pos(u) + d * (L + 1)
		item.ready = math.max(item.ready or 0, G.now() + 1.3)
		S.say(u.model, "30 cm!", c, 0.8)
		-- avviso lungo tutta la riga, mira bloccata
		local n = 4
		for i = 1, n do
			S.warn(S.ground(a0:Lerp(a1, (i - 0.5) / n)), 2.2, 0.7, fxc)
		end
		local bar = S.part({ size = Vector3.new(1.1, 0.2, L), color = c, life = 1.6 })
		local ticks = {}
		for i = 1, 5 do
			ticks[i] = S.part({ size = Vector3.new(0.55, 0.22, 0.14), color = MARK, life = 1.6 })
		end
		local pivot = CFrame.lookAt(G.pos(u) + UP * 2, G.pos(u) + UP * 2 + d)
		local function draw(ang)
			local cf = pivot * CFrame.Angles(ang, 0, 0) * CFrame.new(0, 0, -L / 2 - 1)
			bar.CFrame = cf
			for i = 1, 5 do
				ticks[i].CFrame = cf * CFrame.new(-0.25, 0, L / 2 - i * L / 6)
			end
		end
		-- si alza sopra la testa e trema, poi cala di piatto
		S.anim(0.7, function(a)
			draw(1.3 * S.ease.out(a) + math.sin(a * 40) * 0.03)
		end, function()
			S.anim(0.12, function(a)
				draw(1.3 - 1.55 * a)
			end, function()
				S.fade(bar, 0.5)
				for i = 1, 5 do
					S.fade(ticks[i], 0.5)
				end
				if not u.alive then
					return
				end
				S.show("label", a0:Lerp(a1, 0.6) + UP * 4, { tx = "TAC!", c = c, size = 1.3 })
				S.fx("line", { c = fxc, from = S.ground(a0) + UP * 0.3, to = S.ground(a1) + UP * 0.3, w = 1 })
				local seen = {}
				local list = S.sweep(u, a0, a1, 2.2, 11 * k, { knock = 25, stun = 0.8, fx = item.fx, bag = w }, seen)
				for i = 1, #list do
					local o = list[i]
					S.show("bubble", o, { tx = "FFFU! FFFU!", c = OUCH })
					S.show("glyphs", o, { tx = "~", c = OUCH, n = 4, mode = "rise", dur = 1 })
				end
			end)
		end)
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 0 then
				return false
			end
			return smack(ps, item, w)
		end,
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 == 0 then
				return
			end
			local u = ps.unit
			if not (u and u.alive and u.root) then
				return
			end
			-- il righello si allunga a ogni colpo normale e si accende la tacca
			local step = (w.n or 1) % 3
			local L = 4 + step * 3
			local bar, cf = ruler(u, S.dir(u, ps.aim), L, item.colors[1] or BLUE, 0.45)
			bar.Material = Enum.Material.Neon
			S.show("label", (cf * CFrame.new(0, 1, -L / 2)).Position, { tx = (step * 10) .. " cm", c = item.colors[1] or BLUE })
		end,
	}
end
