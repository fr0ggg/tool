-- JUDO (stella F, mischia): le prese normali restano. Al primo colpo e poi ogni quarto sotto i tuoi piedi si
-- srotola un tatami e ti sciogli la cintura: la lanci come un lazo sul nemico (cerchio sotto di lui,
-- l'avviso). Se lo prendi lo tiri a te, lo fai volare sopra la tua testa e lo sbatti sul tatami dietro di
-- te: "IPPON!", e resta li' stordito a guardare il cielo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local MAT = Color3.fromRGB(120, 170, 90)

	local function throw(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(40, 90, 220))
		local dir = S.dir(u, ps.aim)
		local foe = G.nearestEnemy(u.team, G.pos(u) + dir * 8, 12)
		local at = S.ground(foe and G.pos(foe) or (G.pos(u) + dir * 8))
		dir = G.flatDir(G.pos(u), at)
		local me0 = S.ground(G.pos(u))
		item.ready = math.max(item.ready or 0, G.now() + 2)
		S.say(u.model, "PRONTO!", WHITE, 0.6)
		-- il tatami si srotola sotto di te verso il nemico
		local mat = S.part({ size = Vector3.new(8, 0.15, 0.2), color = MAT, mat = "Fabric", life = 2.8 })
		local edge = S.part({ size = Vector3.new(8.4, 0.12, 0.2), color = item.colors[1] or WHITE, mat = "Fabric", life = 2.8 })
		S.anim(0.3, function(a)
			local L = 0.2 + 15.8 * a
			if mat.Parent then
				mat.Size = Vector3.new(8, 0.15, L)
				edge.Size = Vector3.new(8.4, 0.12, L + 0.4)
				mat.CFrame = S.face(me0 + dir * (L / 2 - 8) + UP * 0.1, dir)
				edge.CFrame = S.face(me0 + dir * (L / 2 - 8) + UP * 0.07, dir)
			end
		end)
		S.warn(at, 3, 0.6, c)
		-- la cintura vola come un lazo
		local belt = S.part({ size = Vector3.new(0.25, 0.25, 1), color = item.colors[1] or WHITE, mat = "Fabric", life = 1.6 })
		S.anim(0.6, function(a)
			if belt.Parent and u.alive then
				local h = G.pos(u) + UP * 1.5 + dir
				local tipP = h:Lerp(at + UP * 1.5, S.ease.out(a)) + UP * math.sin(a * math.pi) * 2
				belt.Size = Vector3.new(0.25, 0.25, math.max(0.5, (tipP - h).Magnitude))
				belt.CFrame = CFrame.lookAt((h + tipP) / 2, tipP)
			end
		end)
		S.seq({
			{ 0.6, function()
				if not u.alive then
					S.remove(belt)
					return
				end
				local list = S.targets(u.team, at, 3)
				local o = list[1] and list[1].u
				if not o then
					S.say(u.model, "MANCATO...", WHITE, 0.7)
					S.fade(belt, 0.3)
					return
				end
				S.show("label", G.pos(o) + UP * 4, { tx = "PRESO!", c = c, size = 0.9 })
				S.hitOne(u, o, 4 * k, { knock = 0, fx = item.fx, bag = w })
				-- tirato verso di te
				G.knock(o, G.flatDir(G.pos(o), G.pos(u)) * 55 + UP * 8)
				S.fade(belt, 0.4)
				G.after(0.35, function()
					if not (u.alive and o.alive) then
						return
					end
					-- sopra la testa e giu' dall'altra parte
					S.fx("swing", { model = u.model, c = c, arc = 180, reach = 4 })
					S.say(u.model, "HOP!", WHITE, 0.5)
					G.knock(o, -dir * 45 + UP * 55)
					G.after(0.6, function()
						if not (u.alive and o.alive) then
							return
						end
						local land = S.ground(G.pos(o))
						S.hitOne(u, o, 11 * k, { knock = 5, stun = 1.2, fx = item.fx, bag = w })
						S.show("label", land + UP * 5, { tx = "IPPON!", c = c, size = 1.4 })
						S.show("glyphs", o, { tx = "*", c = WHITE, n = 4, mode = "orbit", dur = 1.2 })
						S.shake(land, 0.9)
						S.fx("thud", { pos = land, r = 3 })
					end, "judo atterraggio")
				end, "judo proiezione")
			end },
			{ 2.2, function()
				S.fade(mat, 0.5)
				S.fade(edge, 0.5)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return throw(ps, item, w)
		end,
	}
end
