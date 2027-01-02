-- TURISTA (stella G, evocazione): il turista lentissimo che blocca la strada resta. Ogni tanto si pianta,
-- apre una cartina enorme e la gira sottosopra: "MA DOVE SIAMO?". Arriva una folata ("FIUUU!") che gliela
-- strappa di mano: la cartina vola sbattendo sopra il nemico (cerchio d'avviso) e gli si spiaccica in faccia,
-- "CHE VENTO!": lo avvolge per un attimo e lui gira a vuoto tutto confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(240, 230, 190)
	local RIVER = Color3.fromRGB(80, 150, 230)
	local LAND = Color3.fromRGB(110, 190, 90)

	local function lostMap(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(255, 210, 60))
		S.hold(me, 2.6)
		local map = S.part({ size = Vector3.new(4, 3, 0.08), color = PAPER, mat = "Fabric", life = 3.6 })
		local river = S.part({ size = Vector3.new(0.4, 2.8, 0.1), color = RIVER, life = 3.6 })
		local land = S.part({ size = Vector3.new(1.4, 1, 0.1), color = LAND, life = 3.6 })
		local mcf = CFrame.new()
		local function draw()
			if map.Parent then
				map.CFrame = mcf
				river.CFrame = mcf * CFrame.new(0.6, 0, -0.03) * CFrame.Angles(0, 0, 0.4)
				land.CFrame = mcf * CFrame.new(-1, 0.6, -0.03)
			end
		end
		local function held(rot)
			local h = (me.height or 5) * 0.6
			local p = (me.pos or G.pos(me)) + UP * h
			local f = me.facing or G.flatDir(p, G.pos(t))
			return S.face(p + f * 1.6, f) * CFrame.Angles(0, 0, rot)
		end
		S.say(model, "MA DOVE SIAMO?", c, 1)
		-- 1) apre la cartina e la gira sottosopra
		S.anim(0.8, function(a)
			if me.alive then
				mcf = held(math.pi * S.ease.inOut(a))
				draw()
			end
		end)
		local P
		S.seq({
			{ 0.8, function()
				if not (me.alive and t.alive and S.alive(rec)) then
					S.remove(map)
					S.remove(river)
					S.remove(land)
					return
				end
				-- mira bloccata qui: la cartina vola dritta sul cerchio
				P = S.ground(G.pos(t))
				S.warn(P, 3.5, 0.9, c)
				S.show("label", model, { tx = "FIUUU!", c = Color3.new(1, 1, 1), size = 0.8 })
				S.show("smoke", (me.pos or G.pos(me)) + UP * 3, { c = Color3.fromRGB(220, 230, 240), n = 3 })
				local p0 = mcf.Position
				local p1 = P + UP * 3.5
				local fd = G.flatDir(p0, p1)
				S.anim(0.85, function(a)
					local p = p0:Lerp(p1, a) + UP * math.sin(a * math.pi) * 4
					mcf = S.face(p, fd) * CFrame.Angles(math.sin(a * 25) * 0.7, a * 6, math.sin(a * 17) * 0.5)
					draw()
				end)
			end },
			{ 1.7, function()
				if not (P and me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 5, { tx = "CHE VENTO!", c = c, size = 1.1 })
				S.fx("poof", { c = PAPER, pos = P + UP * 2, r = 3 })
				local _, list = S.hit(me, P, 3.5, 9 * k, { knock = 6, fx = item.fx, bag = rec })
				local victim = list and list[1] and list[1].u
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.5, 1, me)
				end
				-- la cartina resta spiaccicata in faccia a chi e' stato preso, poi vola via
				S.anim(1.2, function(a)
					if victim and victim.alive then
						local vp = G.pos(victim)
						mcf = CFrame.new(vp + UP * 1.5) * CFrame.Angles(0, a * 3, 0) * CFrame.new(0, 0, -1.2)
					else
						mcf = mcf * CFrame.new(0, 0.05, 0)
					end
					draw()
				end, function()
					S.fade(map, 0.3)
					S.fade(river, 0.3)
					S.fade(land, 0.3)
				end)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 2.6,
				fn = function(me, t)
					return lostMap(me, t, rec)
				end,
			}
		end,
	}
end
