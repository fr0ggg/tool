-- NERO DI SEPPIA (stella T, buff): la forchettata di pasta nera che ti fa sparire nel buio resta. In piu',
-- come fanno le seppie, lasci una NUVOLA D'INCHIOSTRO che rotola fino al nemico (il cerchio e' l'avviso) e
-- lo avvolge. Dentro scoppia un gran parapiglia da fumetto: dalla nuvola spuntano spaghetti neri che
-- sventolano, stelline e scritte "POW!", "BAM!", "SBONK!" a ogni spintone. Alla fine la nuvola si
-- dissolve di colpo, "PUFF!", e lui resta li' tutto nero e frastornato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local INK = Color3.fromRGB(15, 15, 25)
	local SHINE = Color3.fromRGB(150, 160, 230)
	local WORDS = { "POW!", "BAM!", "SBONK!" }

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cI = item.colors[1] or INK
		local c = G.fxColor(item.fx, SHINE)
		local P = S.ground(G.pos(e))
		local from = S.ground(G.pos(u))
		local L = 2.6
		local puffs, noodles = {}, {}
		for i = 1, 4 do
			puffs[i] = S.part({ shape = "Ball", size = Vector3.new(3.6, 3.2, 3.6), color = cI, transp = 0.1, life = L })
			noodles[i] = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.3, 0.3), color = cI, life = L, transp = 1 })
		end
		local st = { C = from + UP * 1.6, fight = 0, on = true }
		S.loop(function(dt, t)
			if not (st.on and puffs[1].Parent) then
				return false
			end
			for i = 1, 4 do
				local an = i * math.pi / 2 + t * (2 + st.fight * 6)
				local wob = 1.2 + math.sin(t * 17 + i) * 0.4 * st.fight
				puffs[i].CFrame = CFrame.new(st.C + Vector3.new(math.cos(an) * wob, math.sin(t * 13 + i) * 0.5 * st.fight, math.sin(an) * wob))
				-- gli spaghetti che sventolano fuori dalla nuvola
				local na = i * 1.7 + t * 9
				noodles[i].CFrame = CFrame.new(st.C) * CFrame.Angles(math.sin(na) * 1.2, na, math.cos(na * 0.7)) * CFrame.new(2.6, 0, 0)
			end
			return true
		end, L)
		S.say(u.model, "UNA NUVOLA E VIA!", c, 0.7)
		S.warn(P, 3.8, 0.8, c)
		-- la nuvola rotola fino al nemico
		S.anim(0.55, function(a)
			st.C = from:Lerp(P, S.ease.out(a)) + UP * 1.6
		end, function()
			st.fight = 1
			for i = 1, 4 do
				noodles[i].Transparency = 0
			end
		end)
		for i = 1, 3 do
			G.after(0.6 + i * 0.28, function()
				if not u.alive then
					return
				end
				local an = i * 2.1
				local at = P + Vector3.new(math.cos(an), 0, math.sin(an)) * 2.6 + UP * (3 + i * 0.6)
				S.show("label", at, { tx = WORDS[i], c = c, size = 0.9 + i * 0.1 })
				S.show("sparkle", at, { c = c, n = 4 })
				S.hit(u, P, 3.6, 2 * k, { knock = 3, stun = 0.15, fx = item.fx, bag = bag })
			end, "seppia parapiglia")
		end
		G.after(1.3, function()
			S.warn(P, 4, 0.6, c)
		end, "seppia avviso")
		G.after(1.95, function()
			st.on = false
			for i = 1, 4 do
				local p0 = puffs[i].Position
				S.fly(puffs[i], p0, p0 + (p0 - P).Unit * 4 + UP * 2, 0.35, 1)
				S.fade(puffs[i], 0.35)
				S.fade(noodles[i], 0.2)
			end
			if not u.alive then
				return
			end
			S.show("label", P + UP * 6, { tx = "PUFF!", c = c, size = 1.4 })
			S.show("smoke", P + UP, { c = cI, n = 8 })
			if e.alive then
				S.show("tint", e, { c = cI, dur = 0.8 })
			end
			S.hit(u, P, 4, 6 * k, { knock = 14, up = 8, slow = 1.5, fx = item.fx, bag = bag })
			for _, o in ipairs(S.targets(u.team, P, 4)) do
				if o.u and o.u.alive then
					S.status(o.u, "confuse", 1.2, 1, u)
				end
			end
		end, "seppia puff")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				go(ps, item)
			end, "nero_di_seppia")
		end,
	}
end
