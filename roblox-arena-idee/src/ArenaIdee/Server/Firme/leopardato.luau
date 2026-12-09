-- LEOPARDATO (stella R, summon): la stampa leopardata del vestito prende vita e diventa un gattone di stoffa
-- a macchie che balza sui nemici, come sempre. Ogni tanto si ferma, si scrolla tutto, "SCROLL SCROLL!", e le
-- sue MACCHIE saltano via dalla stoffa: volano sul nemico e gli si appiccicano addosso (ora il leopardato e'
-- lui!). Il gattone sgrana gli occhi, "MACCHIE NUOVE?!", e ci gioca come con un gomitolo: "PAT!" con la
-- zampona da destra, "PAT!" da sinistra (ogni zampata ha il suo cerchio). Poi le macchie tornano a casa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local OCHRE = Color3.fromRGB(215, 160, 60)
	local SPOT = Color3.fromRGB(40, 30, 25)
	local PINK = Color3.fromRGB(250, 160, 180)
	local NSP = 6

	local function play(me, t, rec)
		if not (t and t.alive and me.alive and S.alive(rec)) then
			return false
		end
		if (rec.spotAt or 0) > G.now() then
			return false
		end
		rec.spotAt = G.now() + 3.4
		local item = rec.item
		local k = S.mul(item)
		local c1 = item.colors[1] or OCHRE
		local c2 = item.colors[2] or SPOT
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		S.hold(me, 2.6)
		me.facing = d
		local L = 2.9
		S.say(me.model, "SCROLL SCROLL!", c1, 0.6)
		if me.model and me.model.Parent then
			S.pose(me.model, "Tail", CFrame.Angles(0, 0.8, 0), 0.1)
		end
		-- le macchie volano dal gattone al nemico e gli restano attaccate
		local spots = {}
		for i = 1, NSP do
			local sp = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 1.3, 1.3), color = c2, mat = "Fabric", life = L })
			local ang = i * 2 * math.pi / NSP
			spots[i] = { p = sp, off = Vector3.new(math.cos(ang) * 1.3, 1.2 + (i % 3) * 1.1, math.sin(ang) * 1.3), out = Vector3.new(math.cos(ang), 0, math.sin(ang)) }
			local from = me.pos + UP * 2.5
			S.fly(sp, from, P + spots[i].off, 0.45 + i * 0.04, 3, nil, 1)
		end
		local stuck = false
		local hold = P
		S.loop(function(dt, tt)
			if not spots[1].p.Parent then
				return false
			end
			if stuck then
				if t.alive then
					hold = G.pos(t) - UP * 2.5
				end
				for i = 1, NSP do
					local s = spots[i]
					s.p.CFrame = CFrame.lookAt(hold + s.off, hold + s.off + s.out) * CFrame.Angles(0, math.pi / 2, 0)
				end
			end
			return me.alive
		end, L)
		-- la zampona: cuscinetto + tre polpastrelli
		local paw = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = c1, mat = "Fabric", transp = 1, life = L })
		local beans = {}
		for i = 1, 3 do
			beans[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = PINK, transp = 1, life = L })
		end
		local function swat(s, at, txt)
			local start = P + side * s * 6 + UP * 3
			local stop = P + side * s * 1 + UP * 2.5
			S.seq({
				{ at - 0.6, function()
					S.warn(P + side * s * 2, 3.3, 0.6, c)
					paw.Transparency = 0
					for i = 1, 3 do
						beans[i].Transparency = 0
					end
				end },
				{ at - 0.18, function()
					S.anim(0.18, function(a)
						local p = start:Lerp(stop, a * a)
						paw.CFrame = CFrame.new(p)
						for i = 1, 3 do
							beans[i].CFrame = CFrame.new(p - side * s * 1.1 + d * (i - 2) * 0.75 + UP * 0.4)
						end
					end)
				end },
				{ at, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.show("label", P + UP * 7, { tx = txt, c = c1, size = 1.1 })
					S.hit(me, P + side * s * 2, 3.3, 4 * k, { knock = 12, fx = item.fx, bag = rec })
				end },
			})
		end
		S.seq({
			{ 0.7, function()
				stuck = true
				if me.model and me.model.Parent then
					S.pose(me.model, "Tail", CFrame.Angles(0, -0.8, 0), 0.15)
				end
				S.say(me.model, "MACCHIE NUOVE?!", c2, 0.7)
			end },
		})
		swat(1, 1.3, "PAT!")
		swat(-1, 1.95, "PAT!")
		S.seq({
			{ 2.2, function()
				stuck = false
				paw.Transparency = 1
				for i = 1, 3 do
					beans[i].Transparency = 1
				end
				for i = 1, NSP do
					local sp = spots[i].p
					if sp.Parent and me.alive then
						S.fly(sp, sp.Position, me.pos + UP * 2.5, 0.4, 3, function()
							S.remove(sp, 0)
						end, 1)
					end
				end
				if me.model and me.model.Parent then
					S.pose(me.model, "Tail", CFrame.new(), 0.2)
				end
			end },
			{ 2.6, function()
				S.release(me)
				S.remove(paw, 0)
				for i = 1, 3 do
					S.remove(beans[i], 0)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 30,
				pause = 2.6,
				fn = function(me, t)
					return play(me, t, rec)
				end,
			}
		end,
	}
end
