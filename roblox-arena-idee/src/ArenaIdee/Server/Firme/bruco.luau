-- BRUCO (stella E, arma): gli sputi di seta normali restano. Al primo colpo e poi ogni 6 il bruco si
-- impenna ("SPLURT!", cerchio sul nemico) e gli spara un filo di seta lunghissimo: il nemico viene avvolto
-- giro dopo giro in un bozzolo bianco e rallenta sempre di piu'. Il bozzolo trema ("CRIC... CRIC...") e
-- poi SCOPPIA: ne esce una farfallina che svolazza davanti alla faccia del nemico e lo confonde.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILK = Color3.fromRGB(250, 250, 240)
	local LEAF = Color3.fromRGB(150, 220, 90)
	local WING = Color3.fromRGB(255, 170, 60)

	local function cocoon(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c1 = item.colors[1] or LEAF
		local cw = item.colors[2] or WING
		local ce = G.fxColor(item.fx, SILK)
		local e = S.enemy(u, 35)
		if not e then
			return false
		end
		item.ready = math.max(item.ready or 0, G.now() + 1)
		local P = S.ground(G.pos(e))
		S.say(u.model, "SPLURT!", c1, 0.6)
		S.warn(P, 3, 0.55, ce)
		G.after(0.55, function()
			if not (u.alive and e.alive) then
				return
			end
			S.fx("line", { from = G.pos(u) + UP * 2, to = G.pos(e) + UP, c = ce, w = 0.15 })
			local n = S.hit(u, P, 3, 2 * k, { knock = 0, fx = item.fx, bag = w })
			if n == 0 then
				return
			end
			-- il bozzolo: anelli di seta che si aggiungono uno alla volta
			local rings = {}
			S.loop(function(dt, t)
				if not (u.alive and e.alive) or t > 2.2 then
					for i = 1, #rings do
						S.remove(rings[i])
					end
					return false
				end
				local want = math.min(6, 1 + math.floor(t / 0.22))
				while #rings < want do
					rings[#rings + 1] = S.part({ shape = "Ball", size = Vector3.new(2.6, 1.2, 2.6), color = SILK, mat = "Fabric", transp = 0.15, life = 3 })
					S.status(e, "slow", 0.6, 0.3 + #rings * 0.1, u)
				end
				local base = G.pos(e) + UP * -2
				local shake = (t > 1.4) and math.sin(t * 50) * 0.15 or 0
				for i = 1, #rings do
					if rings[i].Parent then
						rings[i].CFrame = CFrame.new(base + UP * (i * 0.75) + Vector3.new(shake, 0, 0)) * CFrame.Angles(0, t * 4 + i, 0)
					end
				end
				if t > 1.4 and not rings.warned then
					rings.warned = true
					S.say(e.model, "CRIC... CRIC...", ce, 0.6)
					S.warn(G.pos(e), 3.5, 0.6, cw)
				end
				return true
			end, 3)
			G.after(2.2, function()
				if not (u.alive and e.alive) then
					return
				end
				local Q = G.pos(e)
				S.fx("poof", { pos = Q, r = 3, c = SILK })
				S.show("label", Q + UP * 4, { tx = "POP!", c = cw })
				S.hit(u, Q, 3.5, 6 * k, { knock = 14, fx = item.fx, bag = w })
				S.status(e, "confuse", 1.6, 1, u)
				-- la farfallina che svolazza davanti alla faccia
				local wings = {
					S.part({ size = Vector3.new(0.9, 0.08, 0.7), color = cw, neon = true, life = 2 }),
					S.part({ size = Vector3.new(0.9, 0.08, 0.7), color = cw, neon = true, life = 2 }),
				}
				S.anim(1.8, function(a)
					if not e.alive then
						return
					end
					local tt = a * 1.8
					local ep = G.pos(e)
					local face = e.root and e.root.CFrame.LookVector or Vector3.new(0, 0, -1)
					local p = ep + UP * 1.6 + face * 1.5 + Vector3.new(math.cos(tt * 5), math.sin(tt * 9) * 0.3, math.sin(tt * 5)) * 0.8
					local flap = math.sin(tt * 40) * 0.9
					for s = 1, 2 do
						local sg = (s == 1) and -1 or 1
						if wings[s].Parent then
							wings[s].CFrame = CFrame.new(p) * CFrame.Angles(0, tt * 3, sg * flap) * CFrame.new(sg * 0.45, 0, 0)
						end
					end
				end, function()
					for s = 1, 2 do
						if wings[s].Parent then
							S.fly(wings[s], wings[s].Position, wings[s].Position + UP * 8, 0.6, 0, function()
								S.remove(wings[s])
							end)
						end
					end
				end)
				S.say(e.model, "CHE CONFUSIONE!", cw, 0.8)
			end, "firma")
		end, "firma")
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 then
				return false
			end
			return cocoon(ps, item, w)
		end,
	}
end
