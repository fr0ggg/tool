-- BAMBOLOTTO (stella K, summon): il bambolotto piagnone che attira i nemici resta. In piu' ogni tanto smette
-- di piangere, batte le manine e dice "GIOCHIAMO!": lancia quattro CUBETTI colorati con le lettere A, B,
-- C, D che atterrano attorno al nemico come un recinto (il cerchio e' l'avviso), poi un cubone gli piomba
-- sopra come tetto: "CASETTA!". Il bambolotto ride "EHEH!", batte forte le mani e... "PATATRAC!": la casetta
-- crolla e i cubetti schizzano via insieme al nemico.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COLS = {
		Color3.fromRGB(240, 70, 70), Color3.fromRGB(250, 210, 50), Color3.fromRGB(70, 140, 240),
		Color3.fromRGB(80, 200, 100), Color3.fromRGB(250, 150, 200),
	}
	local LETTERS = { "A", "B", "C", "D" }

	local function clap(me, n, gap)
		for i = 1, n do
			G.after((i - 1) * gap, function()
				if me.alive and me.model then
					S.pose(me.model, "ArmL", CFrame.Angles(math.rad(-70), 0, math.rad(-35)), gap * 0.45)
					S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-70), 0, math.rad(35)), gap * 0.45)
					G.after(gap * 0.5, function()
						if me.alive and me.model then
							S.pose(me.model, "ArmL", CFrame.Angles(math.rad(-70), 0, math.rad(15)), gap * 0.45)
							S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-70), 0, math.rad(-15)), gap * 0.45)
						end
					end, "bambolotto mani")
				end
			end, "bambolotto batti")
		end
	end

	local function play(me, target, rec)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive and me.alive and me.model) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(120, 190, 255))
		local P = S.ground(G.pos(target))
		local L = 3.3
		S.hold(me, 2.8)
		S.say(me.model, "GIOCHIAMO!", c, 0.8)
		S.pose(me.model, "Head", CFrame.Angles(0, 0, 0.3), 0.2)
		clap(me, 3, 0.22)
		S.warn(P, 3.4, 1.4, c)
		local blocks = {}
		local from = me.pos + UP * 2.5
		for i = 1, 4 do
			G.after(0.15 + (i - 1) * 0.18, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				local a = i * math.pi / 2 + 0.4
				local to = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 2.6) + UP * 0.9
				local b = S.part({ size = Vector3.new(1.8, 1.8, 1.8), cf = CFrame.new(from), color = COLS[i], life = L })
				blocks[#blocks + 1] = b
				S.fly(b, from, to, 0.4, 5, function()
					S.show("label", to + UP * 1.8, { tx = LETTERS[i], c = COLS[i], size = 0.6 })
					S.fx("thud", { pos = to, r = 1 })
				end, 2)
			end, "bambolotto cubetto")
		end
		-- il cubone tetto
		G.after(0.95, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			local roof = S.part({ size = Vector3.new(3.4, 1.6, 3.4), cf = CFrame.new(from), color = item.colors[3] or COLS[5], life = L })
			blocks[#blocks + 1] = roof
			S.fly(roof, from, P + UP * 4.8, 0.45, 6, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 7.5, { tx = "CASETTA!", c = c, size = 1.1 })
				S.hit(u, P, 3.4, 3 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = rec })
			end, 1)
		end, "bambolotto tetto")
		G.after(1.75, function()
			if not (S.alive(rec) and me.alive and me.model) then
				return
			end
			S.say(me.model, "EHEH!", c, 0.5)
			S.pose(me.model, "Head", CFrame.Angles(0, 0, -0.3), 0.2)
			S.warn(P, 3.8, 0.6, Color3.fromRGB(255, 120, 160))
			clap(me, 2, 0.28)
		end, "bambolotto ride")
		G.after(2.4, function()
			for i = 1, #blocks do
				local b = blocks[i]
				if b.Parent then
					local p0 = b.Position
					local out = G.flatDir(P, p0)
					if out.Magnitude < 0.1 then
						out = Vector3.new(math.cos(i), 0, math.sin(i))
					end
					S.fly(b, p0, S.ground(p0 + out * 8) + UP * 0.9, 0.5, 4, function()
						S.fade(b, 0.3)
					end, 3)
				end
			end
			if me.alive and me.model then
				S.pose(me.model, "Head", CFrame.new(), 0.2)
				S.pose(me.model, "ArmL", CFrame.new(), 0.3)
				S.pose(me.model, "ArmR", CFrame.new(), 0.3)
			end
			if not (S.alive(rec) and u.alive) then
				return
			end
			S.show("label", P + UP * 7, { tx = "PATATRAC!", c = c, size = 1.4 })
			S.show("confetti", P + UP * 3, { c = COLS[1], c2 = COLS[3], n = 10 })
			S.hit(u, P, 3.8, 6 * k, { knock = 22, up = 12, fx = item.fx, bag = rec })
		end, "bambolotto patatrac")
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.bbN = (rec.bbN or 0) + 1
			if rec.bbN ~= 1 then
				return
			end
			u.special = {
				every = 7,
				range = 40,
				pause = 2.8,
				next = G.now() + 0.5,
				fn = function(me, t)
					return play(me, t, rec)
				end,
			}
		end,
	}
end
