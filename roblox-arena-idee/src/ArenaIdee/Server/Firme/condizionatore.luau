-- CONDIZIONATORE (stella J, aura): l'aria gelida attorno a te resta. In piu' sopra di te compare lo
-- split bianco: l'aletta si apre, "16 GRADI!", e soffia un getto azzurro dritto sul nemico (cerchio
-- d'avviso). "BRRR!": gli prende il COLPO D'ARIA, al collo gli spunta una sciarpona di lana e trema.
-- Poi gli pizzica il naso: "AH... AAH..." (secondo cerchio) e "ETCIU'!": lo starnuto lo spara all'indietro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 248, 250)
	local ICE = Color3.fromRGB(140, 210, 255)
	local WOOL = Color3.fromRGB(220, 60, 70)

	local function draught(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WHITE
		local c = G.fxColor(item.fx, item.colors[2] or ICE)
		local box = S.part({ size = Vector3.new(5, 1.6, 1.6), color = cW, life = 3.4 })
		local flap = S.part({ size = Vector3.new(4.6, 0.12, 0.8), color = cW, life = 3.4 })
		local led = S.part({ size = Vector3.new(0.6, 0.25, 0.1), color = c, neon = true, life = 3.4 })
		local scarf = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 2.2, 2.2), color = WOOL, mat = "Fabric", transp = 1, life = 3.4 })
		local tail = S.part({ size = Vector3.new(0.6, 1.6, 0.2), color = WOOL, mat = "Fabric", transp = 1, life = 3.4 })
		local st = { flap = 0, scarf = false }
		S.loop(function(dt, t)
			if not (box.Parent and u.alive and u.root) or t > 3.3 then
				return false
			end
			local cf = u.root.CFrame * CFrame.new(0, 6.5, 1.5)
			box.CFrame = cf
			flap.CFrame = cf * CFrame.new(0, -0.8, -0.8) * CFrame.Angles(-st.flap, 0, 0) * CFrame.new(0, 0, 0.4)
			led.CFrame = cf * CFrame.new(1.8, 0.3, -0.82)
			if st.scarf and e.alive then
				local neck = G.pos(e) + UP * 1.5
				scarf.CFrame = CFrame.new(neck) * CFrame.Angles(0, 0, math.pi / 2)
				tail.CFrame = CFrame.new(neck + Vector3.new(0.6, -0.9, -0.9)) * CFrame.Angles(0.2, 0, math.sin(t * 14) * 0.25)
			end
			return true
		end, 3.4)
		S.anim(0.4, function(a)
			st.flap = a * 1.1
		end)
		S.say(box, "16 GRADI!", c, 0.8)
		local P, P2, d
		S.seq({
			{ 0.35, function()
				if not (u.alive and e.alive) then
					return
				end
				P = S.ground(G.pos(e))
				S.warn(P, 4.5, 0.65, c)
				S.fx("line", { c = c, from = box.Position, to = P + UP * 2, w = 1.2 })
				S.show("smoke", P + UP * 3, { c = c, n = 6 })
			end },
			{ 1.0, function()
				if not (u.alive and P) then
					return
				end
				S.fx("cone", { c = c, dir = G.flatDir(G.pos(u), P), from = box.Position, range = (P - box.Position).Magnitude })
				S.show("label", P + UP * 6, { tx = "BRRR!", c = c, size = 1 })
				S.hit(u, P, 4.5, 3 * k, { knock = 4, slow = 1.5, fx = item.fx, bag = bag })
				if e.alive and (G.pos(e) - P).Magnitude < 7 then
					st.scarf = true
					scarf.Transparency = 0
					tail.Transparency = 0
					S.say(G.pos(e) + UP * 3, "COLPO D'ARIA!", WOOL, 0.8)
				end
			end },
			{ 1.55, function()
				if e.alive then
					S.say(G.pos(e) + UP * 3.5, "AH...", cW, 0.4)
					P2 = S.ground(G.pos(e))
					d = G.flatDir(G.pos(u), P2)
					S.warn(P2, 6, 0.85, c)
				end
			end },
			{ 1.95, function()
				if e.alive then
					S.say(G.pos(e) + UP * 3.5, "AAAH...", cW, 0.4)
				end
			end },
			{ 2.4, function()
				if not (u.alive and P2) then
					return
				end
				S.show("label", P2 + UP * 6, { tx = "ETCIU'!", c = cW, size = 1.4 })
				S.fx("nova", { c = c, pos = P2 + UP * 2, r = 6 })
				S.show("sparkle", P2 + UP * 2, { c = c, n = 10 })
				S.hit(u, P2 - d * 2, 6, 6 * k, { knock = 36, up = 10, fx = item.fx, bag = bag })
				st.scarf = false
				S.fly(tail, tail.Position, S.ground(P2 - d * 4) + UP * 0.2, 0.5, 3)
				S.fade(scarf, 0.4)
			end },
			{ 2.9, function()
				S.anim(0.3, function(a)
					st.flap = 1.1 * (1 - a)
				end)
				S.fade(box, 0.4)
				S.fade(flap, 0.4)
				S.fade(led, 0.4)
				if tail.Parent then
					S.fade(tail, 0.4)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			draught(ps, item)
		end,
	}
end
