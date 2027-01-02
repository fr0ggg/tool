-- CANOTTIERA (stella Q, buff): braccia libere, colpi piu' forti e passo svelto come sempre. In piu' la tua
-- canottiera vola dal nemico e gli si infila dalla testa (il cerchio avvisa): "INFILATA!", e lui gira a vuoto
-- senza vedere niente. Poi le spalline si allungano verso il cielo come un elastico, "STREEETCH...", sempre piu'
-- tese... e "TOING!": la canottiera torna su di scatto e se lo porta in alto, prima di mollarlo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local GREY = Color3.fromRGB(190, 190, 195)

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or WHITE
		local c2 = item.colors[2] or GREY
		local c = G.fxColor(item.fx, c2)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 2.9
		local body = S.part({ size = Vector3.new(3.4, 3.6, 2.6), color = c1, mat = "Fabric", transp = 0.15, life = L })
		local hem = S.part({ size = Vector3.new(3.5, 0.4, 2.7), color = c2, mat = "Fabric", life = L })
		local strapL = S.part({ size = Vector3.new(0.5, 1, 0.5), color = c1, mat = "Fabric", life = L })
		local strapR = S.part({ size = Vector3.new(0.5, 1, 0.5), color = c1, mat = "Fabric", life = L })
		-- pos = centro in basso della canottiera; strap = lunghezza delle spalline; squash = schiacciata
		local st = { pos = G.pos(u) + UP * 3, strap = 1, squash = 1, wob = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.pos, st.pos + d) * CFrame.Angles(0, 0, math.sin(t * 18) * st.wob)
			local h = 3.6 * st.squash
			body.Size = Vector3.new(3.4 / math.sqrt(st.squash), h, 2.6)
			body.CFrame = cf * CFrame.new(0, h / 2, 0)
			hem.CFrame = cf * CFrame.new(0, 0.2, 0)
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				local p = (i == 1) and strapL or strapR
				p.Size = Vector3.new(0.5, st.strap, 0.5)
				p.CFrame = cf * CFrame.new(s * 1.1, h + st.strap / 2, 0)
			end
			return true
		end, L)
		S.say(u.root, "INFILATA!", c1, 0.7)
		S.warn(P, 3.5, 0.75, c)
		local from = st.pos
		S.anim(0.7, function(a)
			st.pos = from:Lerp(P + UP * 0.5, a) + UP * (8 * 4 * a * (1 - a))
		end, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 7, { tx = "FLOP!", c = c1, size = 1 })
			local _, list = S.hit(u, P, 3.5, 4 * k, { knock = 0, slow = 1.4, fx = item.fx, bag = bag })
			for i = 1, #list do
				S.status(list[i].u, "confuse", 1.4)
			end
			S.warn(P, 3.5, 1, c)
			st.wob = 0.12
			S.say(P + UP * 9, "STREEETCH...", c2, 0.9)
			-- le spalline si tendono verso il cielo come un elastico
			S.anim(0.85, function(a)
				st.strap = 1 + 11 * S.ease.out(a)
				st.wob = 0.12 + 0.1 * a
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 10, { tx = "TOING!", c = c1, size = 1.3 })
				S.fx("pulse", { c = c, pos = P, r = 4 })
				local _, l2 = S.hit(u, P, 3.5, 9 * k, { knock = 6, up = 40, fx = item.fx, bag = bag })
				for i = 1, #l2 do
					S.status(l2[i].u, "lift", 0.8)
				end
				local p0 = st.pos
				st.wob = 0
				S.anim(0.4, function(a)
					st.pos = p0 + UP * (16 * a)
					st.strap = 12 * (1 - a) + 1
					st.squash = 1 + 0.6 * math.sin(a * math.pi)
				end, function()
					for _, p in ipairs({ body, hem, strapL, strapR }) do
						if p.Parent then
							S.fade(p, 0.3)
						end
					end
				end)
			end)
		end)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				go(ps, item)
			end, "canottiera")
		end,
	}
end
