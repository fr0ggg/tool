-- CONIGLIO PASQUALE (stella G, evocazione): il coniglio lancia ovetti come sempre. Ogni tanto si ferma e
-- batte la zampa per terra tre volte, "TUM! TUM! TUM!": a ogni colpo un ovetto dipinto a righe spunta
-- dal prato proprio sotto il nemico e traballa (cerchio colorato, l'avviso). Dopo un attimo ogni ovetto
-- scoppia in uno schizzo di colore, "SPLAT!", e lancia in aria chi ci e' rimasto sopra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PALETTE = { Color3.fromRGB(255, 170, 200), Color3.fromRGB(150, 210, 255), Color3.fromRGB(255, 230, 120) }
	local WHITE = Color3.fromRGB(255, 255, 255)

	local function egg(me, t, rec, i, k)
		local item = rec.item
		-- il primo colore e' il pelo: gli ovetti usano gli altri due e un giallo
		local c = (i < 3 and item.colors[i + 1]) or PALETTE[i]
		local P = S.ground(G.pos(t))
		local shell = S.part({ shape = "Ball", size = Vector3.new(1.5, 2, 1.5), cf = CFrame.new(P - UP), color = c, life = 1.2 })
		local band = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 1.6, 1.6), cf = CFrame.new(P - UP) * CFrame.Angles(0, 0, math.pi / 2), color = WHITE, life = 1.2 })
		S.warn(P, 3.5, 0.75, c)
		S.anim(0.75, function(a)
			if shell.Parent then
				local y = math.min(1, a * 3)
				local wob = math.sin(a * 40) * 0.25 * a
				local cf = CFrame.new(P + UP * (y * 1.9 - 0.9)) * CFrame.Angles(wob, 0, wob * 0.6)
				shell.CFrame = cf
				band.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
			end
		end, function()
			S.remove(shell)
			S.remove(band)
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.show("props", P + UP, { mode = "ball", c = c, c2 = WHITE, n = 8, size = 0.4 })
			S.show("label", P + UP * (4 + i * 0.4), { tx = "SPLAT!", c = c, size = 0.8 + i * 0.15 })
			local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 4.5, 4.5), cf = CFrame.new(P + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2), color = c, life = 1.6 })
			S.fade(puddle, 1.5)
			S.hit(me, P, 3.5, 5 * k, { knock = 12, up = 18, fx = (i == 3) and item.fx or nil, bag = rec })
		end)
	end

	local function hunt(me, t, rec)
		if not (S.alive(rec) and me.alive and me.model and t and t.alive) then
			return false
		end
		local k = S.mul(rec.item)
		local m = me.model
		S.hold(me, 1.9)
		me.facing = G.flatDir(me.pos, G.pos(t))
		S.say(m, "CACCIA ALL'OVETTO!", PALETTE[1], 0.8)
		for i = 1, 3 do
			G.after(0.15 + (i - 1) * 0.35, function()
				if not (S.alive(rec) and me.alive and m.Parent and t.alive) then
					return
				end
				-- la zampa di dietro batte per terra
				S.pose(m, "LegBR", CFrame.Angles(math.rad(-55), 0, 0), 0.08)
				S.pose(m, "LegBL", CFrame.Angles(math.rad(-55), 0, 0), 0.08)
				G.after(0.12, function()
					if m.Parent then
						S.pose(m, "LegBR", CFrame.new(), 0.08)
						S.pose(m, "LegBL", CFrame.new(), 0.08)
					end
				end, "coniglio zampa")
				me.hover = 0.6
				G.after(0.1, function()
					me.hover = 0
				end, "coniglio salto")
				S.fx("thud", { pos = S.ground(me.pos), r = 2 })
				S.say(m, "TUM!", WHITE, 0.3)
				egg(me, t, rec, i, k)
			end, "coniglio tum")
		end
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 6, range = 30, pause = 1.6, next = G.now() + 0.5, fn = function(me, target)
				return hunt(me, target, rec)
			end }
		end,
	}
end
