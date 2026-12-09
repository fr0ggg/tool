-- MARIMBA (stella I, strike): l'onda di legno normale resta. In piu' spuntano QUATTRO BACCHETTE giganti
-- con la testa di lana, quelle che il marimbista tiene due per mano: legate in cima come un ragno, partono
-- a passetti verso il nemico battendo il pavimento "TIKI-TAKA-TIKI-TAKA". Arrivate li' gli pestano i piedi,
-- poi saltano su tutte insieme, il cerchio si accende e ricadono una dopo l'altra: "TOK-TOK-TOK-TOOOK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(175, 120, 70)
	local YARN = Color3.fromRGB(150, 60, 160)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, YARN)
			local wood = item.colors[2] or WOOD
			local heads, sticks = {}, {}
			for i = 1, 4 do
				heads[i] = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = c, mat = "Fabric", life = 3.6 })
				sticks[i] = S.part({ size = Vector3.new(0.25, 0.25, 5), color = wood, mat = "Wood", life = 3.6 })
			end
			local OFF = { Vector3.new(1.8, 0, 1.8), Vector3.new(-1.8, 0, 1.8), Vector3.new(-1.8, 0, -1.8), Vector3.new(1.8, 0, -1.8) }
			local st = { cen = S.ground(G.pos(u) + dir * 3), mode = "walk", phase = 0, lift = 0, drop = { 0, 0, 0, 0 }, taps = 0 }
			S.loop(function(dt, t)
				if not heads[1].Parent then
					return false
				end
				st.phase = st.phase + dt * 16
				local top = st.cen + UP * (5.5 + st.lift)
				for i = 1, 4 do
					local hp
					if st.mode == "walk" then
						local l = math.max(0, math.sin(st.phase + i * math.pi / 2)) * 1.4
						hp = st.cen + OFF[i] + UP * (0.7 + l)
					else
						local hi = st.cen + OFF[i] * 0.6 + UP * (0.7 + st.lift)
						hp = hi:Lerp(st.cen + OFF[i] * 0.35 + UP * 0.7, st.drop[i])
					end
					heads[i].CFrame = CFrame.new(hp)
					local len = math.max(0.5, (top - hp).Magnitude)
					sticks[i].Size = Vector3.new(0.25, 0.25, len)
					sticks[i].CFrame = CFrame.lookAt((top + hp) / 2, top)
				end
				-- un tic a terra ogni passo (solo suono e anelli)
				local n = math.floor(st.phase / math.pi)
				if st.mode == "walk" and n > st.taps then
					st.taps = n
					if n % 2 == 0 then
						S.show("ring", st.cen + UP * 0.2, { c = c, r = 2.5, dur = 0.25 })
					end
				end
				return t < 3.5
			end, 3.6)
			S.say(heads[1], "TIKI-TAKA!", c, 0.9)
			local P
			local function tok(i, last)
				if not (P and S.alive(rec) and u.alive) then
					return
				end
				S.anim(0.12, function(a)
					st.drop[i] = a * a
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * (5 + i * 0.6), { tx = last and "TOOOK!" or "TOK!", c = c, size = last and 1.4 or 0.7 })
					if last then
						S.fx("nova", { c = c, pos = P + UP, r = 6 })
						S.hit(u, P, 6, 7 * k, { knock = 30, up = 14, stun = 0.5, fx = item.fx, bag = rec })
					else
						S.hit(u, P, 5, 2 * k, { knock = 2, fx = item.fx, bag = rec })
					end
				end)
			end
			S.seq({
				{ 0.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					P = S.ground(e and G.pos(e) or (st.cen + dir * 12))
					S.warn(P, 5, 1.1, c)
					local from = st.cen
					S.anim(1, function(a)
						st.cen = from:Lerp(P, a)
					end)
				end },
				-- pestone sui piedi all'arrivo
				{ 1.4, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 5, { tx = "TIKI-TAKA!", c = c, size = 1 })
					S.hit(u, P, 5, 3 * k, { knock = 0, slow = 1, fx = item.fx, bag = rec })
				end },
				{ 1.55, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					st.mode = "up"
					S.anim(0.35, function(a)
						st.lift = 6 * S.ease.out(a)
					end)
					S.warn(P, 6, 1.1, c)
					S.say(P + UP * 9, "UNO, DUE, TRE...", c, 0.8)
				end },
				{ 2.25, function() tok(1) end },
				{ 2.37, function() tok(2) end },
				{ 2.49, function() tok(3) end },
				{ 2.65, function() tok(4, true) end },
				{ 3.1, function()
					for i = 1, 4 do
						S.fade(heads[i], 0.4)
						S.fade(sticks[i], 0.4)
					end
				end },
			})
		end,
	}
end
