-- BUS TURISTICO (stella R, mount): il bus scoperto a due piani travolge come sempre. Ogni tanto accosta:
-- "SALI E SCENDI!", e lo prende alla lettera. I quattro turisti col cappellino saltano giu' dal piano di
-- sopra uno alla volta e atterrano attorno al nemico (un cerchio per ognuno), "HOP!". Poi "SI RISALE!":
-- spiccano il salto tutti insieme proprio da li' e lo sbalzano in aria, tornando al loro posto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKIN = Color3.fromRGB(240, 200, 160)
	local SHIRTS = { Color3.fromRGB(255, 120, 60), Color3.fromRGB(80, 200, 240), Color3.fromRGB(120, 220, 90), Color3.fromRGB(250, 220, 60) }
	local HAT = Color3.fromRGB(250, 250, 245)
	local TXT = { "HOP!", "HOP!", "HOP!", "HOPLA'!" }

	local function hop(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cR = item.colors[1] or Color3.fromRGB(220, 40, 40)
		local cY = item.colors[2] or Color3.fromRGB(255, 210, 40)
		local c = G.fxColor(item.fx, cY)
		S.hold(me, 3.2)
		local h = S.height(model)
		local top = S.cf(model).Position + UP * (h * 0.5 + 1)
		local P = S.ground(G.pos(t))
		local L = 3.3
		local pp, seats, spots = {}, {}, {}
		for i = 1, 4 do
			pp[i] = {
				S.part({ shape = "Cylinder", size = Vector3.new(1.6, 1.2, 1.2), color = SHIRTS[i], life = L }),
				S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = SKIN, life = L }),
				S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.6, 1.6), color = HAT, life = L }),
			}
			seats[i] = top + Vector3.new((i - 2.5) * 1.3, 0, 0)
			local a = (i - 1) * math.pi / 2 + 0.6
			spots[i] = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 2.6
		end
		local pos = { seats[1], seats[2], seats[3], seats[4] }
		S.loop(function()
			if not pp[1][1].Parent then
				return false
			end
			for i = 1, 4 do
				local p = pos[i]
				pp[i][1].CFrame = CFrame.new(p + UP * 0.8) * CFrame.Angles(0, 0, math.pi / 2)
				pp[i][2].CFrame = CFrame.new(p + UP * 2.1)
				pp[i][3].CFrame = CFrame.new(p + UP * 2.55) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return S.alive(rec) and me.alive
		end, L)
		local function jump(i, from, to, dur, high, done)
			S.anim(dur, function(a)
				pos[i] = from:Lerp(to, a) + UP * (math.sin(a * math.pi) * high)
			end, done)
		end
		S.say(model, "SALI E SCENDI!", cY, 0.8)
		for i = 1, 4 do
			local t0 = 0.45 + (i - 1) * 0.3
			G.after(t0 - 0.25, function()
				S.warn(spots[i], 3, 0.75, c)
			end, "bus avviso")
			G.after(t0, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				jump(i, seats[i], spots[i], 0.5, 6, function()
					if not (S.alive(rec) and me.alive) then
						return
					end
					S.show("label", spots[i] + UP * 4, { tx = TXT[i], c = SHIRTS[i], size = 0.7 })
					S.hit(me, spots[i], 3, 4 * k, { knock = 8, fx = item.fx, bag = rec })
				end)
			end, "bus salto")
		end
		S.seq({
			{ 1.95, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("bubble", P + UP * 5, { tx = "SI RISALE!", c = cR })
				S.warn(P, 4.5, 0.65, c)
			end },
			{ 2.6, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("ring", P + UP, { c = cY, r = 6 })
				S.show("confetti", P + UP * 3, { c = cY, n = 12 })
				S.hit(me, P, 4.5, 9 * k, { knock = 18, up = 16, stun = 0.3, fx = item.fx, bag = rec })
				local back = S.cf(model).Position + UP * (h * 0.5 + 1)
				for i = 1, 4 do
					jump(i, spots[i], back + Vector3.new((i - 2.5) * 1.3, 0, 0), 0.55, 7)
				end
			end },
			{ 3.15, function()
				S.say(model, "PROSSIMA FERMATA!", cR, 0.6)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 8,
				range = 28,
				pause = 3.2,
				next = G.now() + 0.4,
				fn = function(me, t)
					return hop(me, t, rec)
				end,
			}
		end,
	}
end
