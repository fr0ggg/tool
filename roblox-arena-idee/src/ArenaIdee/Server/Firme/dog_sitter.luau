-- DOG SITTER (stella R, summon): i quattro cani al guinzaglio si scatenano tutti insieme come sempre. Ogni
-- tanto il dog sitter fischia, "FIIIT!", e lancia a uno di loro una SCIA DI CROCCANTINI luccicanti che va
-- dritta fino al nemico (i croccantini e il cerchio sono l'avviso). Il cane li spazzola via uno a uno di
-- corsa, "GNAM! GNAM! GNAM!", sempre piu' veloce, e l'ultimo croccantino, il piu' grosso, e' proprio sotto i
-- piedi del nemico: "PRESO!", ci si tuffa sopra e lo ribalta. Poi si siede e da' la zampa: "BRAVO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CROC = Color3.fromRGB(190, 120, 60)
	local GLOW = Color3.fromRGB(255, 220, 120)
	local NT = 6

	local function trail(me, t, rec)
		if not (t and t.alive and me.alive and S.alive(rec)) then
			return false
		end
		if G.now() < (rec.croccT or 0) then
			return false
		end
		rec.croccT = G.now() + 3
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GLOW)
		local P = S.ground(G.pos(t))
		local start = S.ground(me.pos)
		local owner = S.owner(rec)
		S.hold(me, 2.4)
		if owner and owner.model then
			S.say(owner.model, "FIIIT!", Color3.new(1, 1, 1), 0.6)
		end
		me.facing = G.flatDir(start, P)
		local treats = {}
		for i = 1, NT do
			G.after(i * 0.05, function()
				local big = i == NT
				local s = big and 1.6 or 0.7
				treats[i] = S.part({ shape = "Ball", size = Vector3.new(s, s * 0.7, s), color = big and GLOW or CROC, neon = big, life = 2.2, cf = CFrame.new(start:Lerp(P, i / NT) + UP * 0.4) })
			end, "dog_sitter croccantino")
		end
		S.warn(P, 3, 1.3, c)
		S.seq({
			{ 0.35, function()
				if not me.alive then
					return
				end
				local eaten = 0
				S.anim(0.95, function(a)
					if not me.alive then
						return
					end
					local f = a * a
					me.pos = S.ground(start:Lerp(P, f))
					me.hover = math.abs(math.sin(a * math.pi * 6)) * 0.8
					while eaten < NT - 1 and f >= (eaten + 1) / NT do
						eaten = eaten + 1
						if treats[eaten] then
							S.fade(treats[eaten], 0.1)
						end
						if eaten % 2 == 1 then
							S.show("label", me.pos + UP * 4, { tx = "GNAM!", c = CROC, size = 0.6 })
						end
					end
				end, function()
					me.hover = 0
					if not (me.alive and S.alive(rec)) then
						return
					end
					if treats[NT] then
						S.fade(treats[NT], 0.1)
					end
					S.show("label", P + UP * 6, { tx = "PRESO!", c = GLOW, size = 1.3 })
					S.show("props", P + UP, { mode = "ball", c = CROC, n = 6, size = 0.3 })
					S.hit(me, P, 3.2, 7 * k, { knock = 12, up = 16, fx = item.fx, bag = rec })
				end)
			end },
			{ 1.8, function()
				if me.alive and me.model then
					S.pose(me.model, "LegFL", CFrame.Angles(-1.1, 0, 0), 0.2)
					S.say(me.model, "BRAVO!", GLOW, 0.6)
					S.show("sparkle", G.pos(me) + UP * 3, { c = GLOW, n = 5 })
				end
			end },
			{ 2.4, function()
				if me.model and me.model.Parent then
					S.pose(me.model, "LegFL", CFrame.new(), 0.2)
				end
				S.release(me)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 32,
				pause = 2.4,
				fn = function(me, t)
					return trail(me, t, rec)
				end,
			}
		end,
	}
end
