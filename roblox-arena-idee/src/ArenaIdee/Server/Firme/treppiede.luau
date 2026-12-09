-- TREPPIEDE (stella K, build): la fotocamera automatica sul treppiede scatta flash come sempre. In piu'
-- un secondo treppiede con la macchinetta si mette a CAMMINARE sulle sue tre gambe secche fino al nemico,
-- gli si pianta sopra a gambe larghe ("INQUADRATO!") e fa partire l'autoscatto: la lucina rossa fa
-- "BIP... BIP... BIPBIPBIP" sempre piu' veloce (il cerchio e' l'avviso). "FLASH!": lo acceca. Poi le
-- tre gambe si richiudono di scatto attorno a lui, "TAC!", e il treppiede se ne va saltellando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local SILVER = Color3.fromRGB(190, 195, 205)
	local RED = Color3.fromRGB(255, 40, 40)

	local function bar(p, a, b)
		local len = (b - a).Magnitude
		if len < 0.05 then
			return
		end
		p.Size = Vector3.new(len, 0.3, 0.3)
		p.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[1] or BLACK
			local cS = item.colors[2] or SILVER
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 255, 230))
			local L = 4
			local legs = {}
			for i = 1, 3 do
				legs[i] = S.part({ shape = "Cylinder", color = cS, mat = "Metal", life = L })
			end
			local cam = S.part({ size = Vector3.new(2.4, 1.6, 1.4), color = cB, life = L })
			local lens = S.part({ shape = "Cylinder", size = Vector3.new(1, 1.1, 1.1), color = cS, mat = "Glass", life = L })
			local led = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = cB, neon = true, life = L })
			local st = { hub = S.ground(G.pos(u) + dir * 3), y = 4, spread = 1.6, walk = 0, d = dir, blink = 0, hop = 0 }
			S.loop(function(dt, t)
				if not cam.Parent then
					return false
				end
				local H = st.hub + UP * (st.y + st.hop)
				local f = S.face(H, st.d)
				for i = 1, 3 do
					local a = i * 2 * math.pi / 3
					local sw = math.sin(st.walk + a) * 1.1
					local off = Vector3.new(math.cos(a), 0, math.sin(a)) * st.spread + st.d * sw
					local foot = st.hub + off + UP * (math.max(0, math.cos(st.walk + a)) * 0.6 * math.min(1, st.walk) + st.hop)
					bar(legs[i], H, foot)
				end
				cam.CFrame = f * CFrame.new(0, 0.8, 0) * CFrame.Angles(-0.6, 0, 0)
				lens.CFrame = cam.CFrame * CFrame.new(0, 0, -1) * CFrame.Angles(0, math.pi / 2, 0)
				led.CFrame = cam.CFrame * CFrame.new(0.8, 0.85, -0.3)
				if st.blink > 0 then
					led.Color = (math.floor(t * st.blink) % 2 == 0) and RED or cB
				end
				return S.alive(rec)
			end, L)
			S.say(cam, "TIC TOC TIC!", cS, 0.6)
			local P
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					P = S.ground(e and G.pos(e) or spot)
					local d = G.flatDir(st.hub, P)
					if d.Magnitude > 0.1 then
						st.d = d
					end
					local from = st.hub
					S.anim(0.7, function(a)
						st.hub = from:Lerp(P, a)
						st.walk = a * 14
						st.y = 4 + math.abs(math.sin(a * 14)) * 0.5
					end, function()
						st.walk = 0
					end)
				end },
				{ 0.95, function()
					if not P then
						return
					end
					S.anim(0.25, function(a)
						st.spread = 1.6 + 2.4 * S.ease.back(a)
						st.y = 4 + 3 * a
					end)
					S.say(cam, "INQUADRATO!", cS, 0.7)
					S.warn(P, 4, 1.3, c)
					st.blink = 3
					S.show("label", P + UP * 10, { tx = "BIP...", c = RED, size = 0.6 })
				end },
				{ 1.5, function()
					st.blink = 6
					if P then
						S.show("label", P + UP * 10, { tx = "BIP..", c = RED, size = 0.7 })
					end
				end },
				{ 1.9, function()
					st.blink = 16
					if P then
						S.show("label", P + UP * 10, { tx = "BIPBIPBIP", c = RED, size = 0.8 })
					end
				end },
				{ 2.25, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					st.blink = 0
					led.Color = RED
					S.show("label", P + UP * 8, { tx = "FLASH!", c = c, size = 1.4 })
					S.show("flash", P, { c = Color3.new(1, 1, 1), r = 14 })
					S.flash(P + UP * 3, Color3.new(1, 1, 1), 5)
					S.hit(u, P, 4, 8 * k, { knock = 0, stun = 1.1, fx = item.fx, bag = rec })
					S.warn(P, 3, 0.55, c)
				end },
				{ 2.8, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.12, function(a)
						st.spread = 4 - 3.2 * a
					end)
					S.show("label", P + UP * 6, { tx = "TAC!", c = cS, size = 1.1 })
					S.hit(u, P, 3, 5 * k, { knock = 6, up = 18, fx = item.fx, bag = rec })
				end },
				{ 3.1, function()
					local from = st.hub
					local to = from + st.d * 6
					S.anim(0.5, function(a)
						st.hub = from:Lerp(to, a)
						st.hop = math.sin(a * math.pi) * 3
					end)
					S.say(cam, "CHE BELLA FOTO!", cS, 0.6)
				end },
				{ 3.5, function()
					for i = 1, 3 do
						S.fade(legs[i], 0.3)
					end
					S.fade(cam, 0.3)
					S.fade(lens, 0.3)
					S.fade(led, 0.3)
				end },
			})
		end,
	}
end
