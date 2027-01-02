-- SCHIAFFO (stella C, arma): gli schiaffi normali restano. Al primo colpo e poi ogni 3, lo SCHIAFFONE:
-- accanto al nemico davanti a te spunta una mano gigante a cinque dita che si carica di lato ("CARICA...",
-- cerchio sotto di lui). Poi parte di traverso: "CIAFF!". Chi la prende gira su se' stesso cinque volte (i numeri
-- 1-2-3-4-5 saltano fuori uno dopo l'altro, stelline che girano), resta confuso e con la guancia rossa
-- che lampeggia. La mano saluta e sparisce in uno sbuffo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKIN = Color3.fromRGB(255, 200, 170)
	local RED = Color3.fromRGB(255, 70, 80)

	local function bigSlap(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, RED)
		local skin = item.colors[2] or SKIN
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local dir = S.dir(u, ps.aim)
		local reach = 7 * sz
		-- la mano arriva fino al nemico piu' vicino davanti a te (al massimo 16 studs)
		local e = G.nearestEnemy(u.team, G.pos(u) + dir * 8, 9)
		local hitAt = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + dir * (reach * 0.55))
		if e then
			dir = G.flatDir(G.pos(u), hitAt)
		end
		-- la mano: palmo, quattro dita e pollice
		local palm = S.part({ size = Vector3.new(2.6, 3, 0.7) * sz, color = skin, life = 1.6 })
		local fingers = {}
		for i = 1, 5 do
			fingers[i] = S.part({ shape = "Cylinder", size = Vector3.new(i == 5 and 1.3 or 1.8, 0.55, 0.55) * sz, color = skin, life = 1.6 })
		end
		local swing = 0 -- -1 caricata dietro, +1 colpo finito
		local function draw()
			if not (palm.Parent and u.alive and u.root) then
				return
			end
			local side = Vector3.new(-dir.Z, 0, dir.X)
			-- la mano passa di traverso davanti al bersaglio, da destra a sinistra
			local p = hitAt + UP * 2.5 - side * (swing * 3.5 * sz) - dir * 1.5
			local cf = CFrame.lookAt(p, p + side) * CFrame.Angles(0, math.pi / 2, 0)
			palm.CFrame = cf
			for i = 1, 4 do
				fingers[i].CFrame = cf * CFrame.new((i - 2.5) * 0.62 * sz, 2.2 * sz, 0) * CFrame.Angles(0, 0, math.pi / 2)
			end
			fingers[5].CFrame = cf * CFrame.new(1.6 * sz, 0.3 * sz, 0) * CFrame.Angles(0, 0, 0.5)
		end
		S.say(u.model, "CARICA...", c, 0.6)
		S.warn(hitAt, reach * 0.6, 0.6, c)
		S.anim(0.6, function(a)
			swing = -S.ease.out(a)
			draw()
		end)
		S.seq({
			{ 0.6, function()
				if not (u.alive and u.root) then
					return
				end
				S.anim(0.18, function(a)
					swing = -1 + 2 * a
					draw()
				end, function()
					S.fx("poof", { pos = palm.Position, r = 2, c = skin })
					S.remove(palm, 0.3)
					for i = 1, 5 do
						S.remove(fingers[i], 0.3)
					end
				end)
				local list = G.targets(u.team, hitAt, reach * 0.6)
				S.hit(u, hitAt, reach * 0.6, 9 * k, { knock = 35, fx = item.fx, bag = w })
				if #list > 0 then
					S.show("label", hitAt + UP * 5, { tx = "CIAFF!", c = c })
					S.shake(hitAt, 0.8)
				end
				for i = 1, math.min(#list, 3) do
					local t = list[i].u
					S.status(t, "confuse", 2.2, 1, u)
					S.show("tint", t, { c = RED, dur = 2.2 })
					S.show("glyphs", t, { tx = "*", c = Color3.fromRGB(255, 230, 90), n = 5, mode = "orbit", dur = 2 })
					-- cinque giri, contati
					for n = 1, 5 do
						S.seq({
							{ n * 0.16, function()
								if t.alive then
									S.say(G.pos(t) + UP * (1 + n * 0.5), tostring(n), RED, 0.4)
									if t.isNpc then
										local a = n * math.pi * 0.4
										t.facing = Vector3.new(math.cos(a), 0, math.sin(a))
									end
								end
							end },
						})
					end
					local cheek = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.3), color = RED, neon = true, life = 2.2 })
					S.anim(2.2, function(a)
						if cheek.Parent and t.alive then
							cheek.Transparency = 0.2 + 0.4 * math.abs(math.sin(a * 12))
							local side = t.root and t.root.CFrame.RightVector or Vector3.new(1, 0, 0)
							cheek.CFrame = CFrame.new(G.pos(t) + UP * ((t.height or 4) * 0.35 + 1) + side * 0.6)
						end
					end, function()
						S.remove(cheek)
					end)
				end
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return false
			end
			return bigSlap(ps, item, w)
		end,
	}
end
