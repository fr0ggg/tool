-- TESCHIO (stella D, arma): i lanci normali restano. Al primo lancio e poi ogni 3 il teschio batte i
-- denti "CLAC CLAC CLAC" e saltella come una pallina verso il nemico, tre balzi sempre piu' alti.
-- All'ultimo balzo (cerchio scuro sotto di lui) gli salta in testa e si incastra come un elmo: lui non
-- vede piu' niente e barcolla a caso. Dopo un po' il teschio lampeggia e si stacca con un "BONK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BONE = Color3.fromRGB(235, 228, 205)
	local DARK = Color3.fromRGB(90, 40, 130)

	local function hop(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, DARK)
		item.ready = math.max(item.ready or 0, G.now() + 1.6)
		local e = S.enemy(u, 35)
		local start = S.ground(G.pos(u) + S.dir(u, ps.aim) * 2)
		local skull = S.prop("bone", "skull", { item.colors[1] or BONE, item.colors[2] or Color3.fromRGB(30, 30, 30) }, 1.8)
		S.remove(skull, 6)
		S.say(skull, "CLAC CLAC CLAC", BONE, 0.9)
		local P = e and S.ground(G.pos(e)) or S.front(u, 14, ps.aim)
		local a1 = start:Lerp(P, 0.35)
		local a2 = start:Lerp(P, 0.7)
		-- due balzi a terra, poi il salto in testa
		S.fly(skull, start + UP, a1 + UP, 0.35, 2, function()
			S.say(skull, "CLAC!", BONE, 0.3)
			S.fly(skull, a1 + UP, a2 + UP, 0.35, 3, function()
				S.say(skull, "CLAC!", BONE, 0.3)
				local target = e and e.alive and e or nil
				local Q = target and S.ground(G.pos(target)) or P
				S.warn(Q, 2.5, 0.6, c)
				S.fly(skull, a2 + UP, Q + UP * 5, 0.6, 5, function()
					if not (u.alive and skull.Parent) then
						return
					end
					local list = S.targets(u.team, Q, 2.5)
					local v = list[1] and list[1].u
					if not v then
						S.say(skull, "CLAC?", BONE, 0.6)
						S.fly(skull, Q + UP * 5, Q + UP * 0.8, 0.3, 0, function()
							S.fade(skull, 0.5)
						end)
						return
					end
					-- elmo: il teschio segue la testa del nemico
					S.hitOne(u, v, 6 * k, { knock = 0, fx = item.fx, bag = w })
					S.status(v, "blind", 2.2, 1, u)
					S.status(v, "confuse", 2.2, 1, u)
					S.say(v.model, "CHI HA SPENTO LA LUCE?!", Color3.new(1, 1, 1), 1.2)
					local helmet = 2.6
					S.anim(helmet, function(a)
						if not (skull.Parent and v.alive) then
							return
						end
						local wob = math.sin(a * 40) * 0.15
						S.place(skull, CFrame.new(G.pos(v) + UP * (2.6 + math.abs(math.sin(a * 30)) * 0.2)) * CFrame.Angles(0, a * 3, wob))
					end)
					G.after(helmet - 0.6, function()
						if v.alive then
							S.warn(S.ground(G.pos(v)), 3, 0.6, c)
							S.show("sparkle", G.pos(v) + UP * 3, { c = c, n = 8 })
						end
					end, "teschio avviso")
					G.after(helmet, function()
						if not (u.alive and skull.Parent) then
							return
						end
						local at = v.alive and G.pos(v) or S.cf(skull).Position
						S.show("label", at + UP * 4, { tx = "BONK!", c = BONE })
						S.hit(u, at, 3, 6 * k, { knock = 35, fx = item.fx, bag = w })
						S.fly(skull, at + UP * 2.6, S.ground(at + Vector3.new(3, 0, 3)) + UP * 0.8, 0.5, 4, function()
							S.fade(skull, 0.5)
						end, 2)
					end, "teschio via")
				end)
			end)
		end)
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return false
			end
			return hop(ps, item, w)
		end,
	}
end
