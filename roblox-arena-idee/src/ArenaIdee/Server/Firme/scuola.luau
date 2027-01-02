-- SCUOLA (stella C): sopra il punto davanti a te compare la campanella e dondola: "DRIIIN!" (anelli
-- gialli). Sotto ai nemici vicini si accendono i cerchi, poi spuntano un banco e una sedia: si devono
-- sedere a fare i compiti ("COMPITI!", numeri che girano sopra la testa) e restano fermi. Dietro si
-- alza la lavagna con il problema del giorno. Seconda campanella: "RICREAZIONE!" -> i banchi
-- scattano in aria come molle e lanciano via gli studenti, tra una pioggia di aeroplanini di carta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 215, 70)
	local WOOD = Color3.fromRGB(170, 120, 70)
	local SUMS = { "2+2=?", "7x8=?", "9-3=?", "12:4=?" }

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or GOLD)
		local seat = item.colors[3] or Color3.fromRGB(80, 170, 90)
		local stuff = {}
		rec.scuolaStuff = stuff

		-- 1) la campanella che dondola
		local top = spot + UP * 9
		local bell = S.prop("bell", "bell", { GOLD, GOLD, Color3.fromRGB(90, 60, 30) }, 2.5)
		stuff[#stuff + 1] = bell
		local function ring(t0, txt)
			S.say(bell, txt, c, 1.2)
			S.show("ring", top, { c = c, n = 3, r = 14 })
			S.anim(1.2, function(a)
				if bell.Parent then
					local sw = math.sin((a + t0) * 40) * 0.6 * (1 - a)
					S.place(bell, S.face(top, dir) * CFrame.Angles(0, 0, sw) * CFrame.new(0, -2, 0))
				end
			end)
		end
		S.place(bell, S.face(top, dir) * CFrame.new(0, -2, 0))
		ring(0, "DRIIIN!")

		-- 2) chi e' vicino (scelto dopo il primo squillo): cerchi, poi banco e sedia
		local kids = {}
		S.seq({ { 0.3, function()
			if not S.alive(rec) then
				return
			end
			local list = G.targets(u.team, spot, 28)
			for i = 1, math.min(#list, 3) do
				kids[i] = { t = list[i].u, pos = S.ground(G.pos(list[i].u)) }
				S.warn(kids[i].pos, 3.5, 0.8, c)
			end
		end } })
		local board = S.prop("art", "blackboard", { Color3.fromRGB(40, 70, 50), WOOD }, 4)
		stuff[#stuff + 1] = board
		local bpos = S.ground(spot - dir * 2)
		S.place(board, S.face(bpos - UP * 4, dir))

		S.seq({
			{ 1.1, function()
				if not S.alive(rec) then
					return
				end
				S.anim(0.5, function(a)
					if board.Parent then
						S.place(board, S.face(bpos - UP * 4 * (1 - S.ease.out(a)), dir))
					end
				end)
				S.show("bubble", board, { tx = SUMS[math.random(1, #SUMS)], c = Color3.new(1, 1, 1) })
				for i = 1, #kids do
					local kd = kids[i]
					local face = G.flatDir(kd.pos, spot)
					local desk = S.prop("table", "desk", { WOOD, seat }, 2.5)
					local chair = S.prop("chair", "", { seat, WOOD }, 3)
					stuff[#stuff + 1] = desk
					stuff[#stuff + 1] = chair
					kd.desk = desk
					S.place(desk, S.face(kd.pos + face * 2, -face))
					S.place(chair, S.face(kd.pos - face * 0.5, face))
					S.grow(desk, 0.2, 1, 0.3)
					S.grow(chair, 0.2, 1, 0.3)
					S.fx("poof", { pos = kd.pos, r = 3, c = WOOD })
					if kd.t.alive then
						S.hitOne(u, kd.t, 4 * k, { knock = 0, fx = item.fx, bag = rec })
						S.status(kd.t, "stun", 2.4, 1, u)
						S.show("label", kd.pos + UP * 5, { tx = "COMPITI!", c = c })
						S.show("glyphs", kd.t, { tx = "+-x=", c = Color3.new(1, 1, 1), mode = "spin" })
					end
				end
			end },
			-- 3) seconda campanella: avviso sui banchi, poi i banchi-molla
			{ 2.9, function()
				if not S.alive(rec) then
					return
				end
				ring(0.3, "RICREAZIONE!")
				for i = 1, #kids do
					S.warn(kids[i].pos, 4, 0.7, Color3.fromRGB(255, 90, 60))
				end
			end },
			{ 3.6, function()
				if not S.alive(rec) then
					return
				end
				for i = 1, #kids do
					local kd = kids[i]
					S.hit(u, kd.pos, 4, 10 * k, { knock = 20, up = 70, fx = item.fx, bag = rec })
					S.show("props", kd.pos + UP * 2, { c = Color3.new(1, 1, 1), n = 8, mode = "wedge" })
					S.fx("jump", { pos = kd.pos, c = c })
					if kd.desk and kd.desk.Parent then
						local d = kd.desk
						local from = S.cf(d).Position
						S.fly(d, from, from + UP * 3 + dir * 4, 0.6, 8, function()
							S.fade(d, 0.4)
						end, 1)
					end
				end
				S.show("confetti", spot + UP * 4, { c = c, c2 = Color3.new(1, 1, 1) })
			end },
			{ 4.9, function()
				for i = 1, #stuff do
					if stuff[i].Parent then
						S.fade(stuff[i], 0.6)
					end
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 6
			rec.expires = G.now() + 6
			dir = dir or S.dir(u)
			run(rec, spot or S.front(u, 6), dir)
		end,
		onEnd = function(rec)
			for _, m in ipairs(rec.scuolaStuff or {}) do
				S.remove(m)
			end
		end,
	}
end
